#!/usr/bin/env python3
"""Render the Spark Lingo app icons ("Script burst") as PNGs.

Eight round-capped strokes, each in a course accent from app/theme.js, on a
white tile. Pure standard library, so it runs anywhere:
    python3 scripts/make_icons.py
Writes web/icons/*.png, web/favicon.png and the Android launcher icons.
"""
import math
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TILE = (0xFF, 0xFF, 0xFF)
# Same geometry as BURST in app/ui.js (a 100x100 box).
BURST = [
    (50, 34, 50, 6), (61.3, 38.7, 74, 26), (66, 50, 94, 50), (61.3, 61.3, 74, 74),
    (50, 66, 50, 94), (38.7, 61.3, 26, 74), (34, 50, 6, 50), (38.7, 38.7, 26, 26),
]
# Course accents (es, fr, ar, zh, de, ko, ja, en), matching --burst-1..8.
COLORS = [
    (0xB5, 0x47, 0x08), (0x2F, 0x55, 0xC4), (0x0F, 0x76, 0x6E), (0xA3, 0x12, 0x2F),
    (0x8A, 0x5A, 0x00), (0x1D, 0x4E, 0xD8), (0xC2, 0x41, 0x0C), (0x33, 0x41, 0x55),
]
SS = 4  # supersampling per axis


def seg_dist(px, py, x1, y1, x2, y2):
    dx, dy = x2 - x1, y2 - y1
    t = max(0.0, min(1.0, ((px - x1) * dx + (py - y1) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - (x1 + t * dx), py - (y1 + t * dy))


def in_round_rect(x, y, size, r):
    cx = min(max(x, r), size - r)
    cy = min(max(y, r), size - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def render(size, mark_frac, radius_frac, full_bleed, tile_on=True, stroke=9.0):
    """mark_frac: share of the icon the 100-unit burst box occupies."""
    s = size * mark_frac / 100
    off = (size - 100 * s) / 2
    segs = [(off + a * s, off + b * s, off + c * s, off + d * s) for a, b, c, d in BURST]
    half = stroke * s / 2
    r = size * radius_frac
    rows = []
    n = SS * SS
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            tile = 0
            acc = [0, 0, 0]
            ink = 0
            for sy in range(SS):
                for sx in range(SS):
                    px = x + (sx + 0.5) / SS
                    py = y + (sy + 0.5) / SS
                    if not (full_bleed or in_round_rect(px, py, size, r)):
                        continue
                    tile += 1
                    for i, (x1, y1, x2, y2) in enumerate(segs):
                        if seg_dist(px, py, x1, y1, x2, y2) <= half:
                            c = COLORS[i]
                            acc[0] += c[0]
                            acc[1] += c[1]
                            acc[2] += c[2]
                            ink += 1
                            break
            if not tile_on:
                # Foreground layer only: coloured strokes on transparent.
                if ink:
                    row += bytes([round(acc[k] / ink) for k in range(3)] + [round(255 * ink / n)])
                else:
                    row += bytes([0, 0, 0, 0])
                continue
            if tile == 0:
                row += bytes([0, 0, 0, 0])
                continue
            bg = tile - ink
            col = [round((acc[k] + TILE[k] * bg) / tile) for k in range(3)]
            row += bytes(col + [round(255 * tile / n)])
        rows.append(bytes(row))
    return png(size, size, b"".join(rows))


def png(w, h, raw):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def write(path, data):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)
    print("wrote", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    write("web/icons/Icon-192.png", render(192, 0.76, 0.22, False))
    write("web/icons/Icon-512.png", render(512, 0.76, 0.22, False))
    # Maskable: full-bleed tile, burst inside the 80% safe zone.
    write("web/icons/Icon-maskable-192.png", render(192, 0.6, 0, True))
    write("web/icons/Icon-maskable-512.png", render(512, 0.6, 0, True))
    # Favicon: white tile (readable on light and dark browser chrome), heavier strokes.
    write("web/favicon.png", render(64, 0.84, 0.22, False, stroke=12))
    # Source for Android launcher icons (Capacitor assets / Android Studio Image Asset).
    write("mobile/resources/icon.png", render(1024, 0.6, 0, True))
    # Android launcher icons (legacy square/round + adaptive foreground layer).
    res = "mobile/android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        write(f"{res}/mipmap-{density}/ic_launcher.png", render(px, 0.76, 0.22, False, stroke=10))
        write(f"{res}/mipmap-{density}/ic_launcher_round.png", render(px, 0.66, 0.5, False, stroke=10))
        # Adaptive foreground is 108dp with a 66dp safe zone: keep the burst inside it.
        write(f"{res}/mipmap-{density}/ic_launcher_foreground.png", render(px * 108 // 48, 0.56, 0, True, tile_on=False))
