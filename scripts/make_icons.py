#!/usr/bin/env python3
"""Render the Spark Lingo app icons (terracotta tile + white bolt) as PNGs.

Pure standard library, so it runs anywhere: python3 scripts/make_icons.py
Writes web/icons/*.png, web/favicon.png and the Android launcher source icon.
"""
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOP = (0xD9, 0x6B, 0x27)
BOTTOM = (0x9A, 0x48, 0x15)
# Bolt from app/ui.js, in a 24x24 box.
BOLT = [(13, 2), (4, 14), (10, 14), (9, 22), (18, 10), (12, 10)]
SS = 3  # supersampling per axis


def inside(px, py, poly):
    hit = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
            hit = not hit
        j = i
    return hit


def in_round_rect(x, y, size, r):
    cx = min(max(x, r), size - r)
    cy = min(max(y, r), size - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def render(size, bolt_scale, radius_frac, full_bleed, tile_on=True):
    s = size / 24 * bolt_scale
    off = (size - 24 * s) / 2
    poly = [(off + x * s, off + y * s) for x, y in BOLT]
    r = size * radius_frac
    rows = []
    for y in range(size):
        row = bytearray([0])
        t = y / max(1, size - 1)
        bg = tuple(round(TOP[k] + (BOTTOM[k] - TOP[k]) * t) for k in range(3))
        for x in range(size):
            tile = bolt = 0
            for sy in range(SS):
                for sx in range(SS):
                    px = x + (sx + 0.5) / SS
                    py = y + (sy + 0.5) / SS
                    if full_bleed or in_round_rect(px, py, size, r):
                        tile += 1
                        if inside(px, py, poly):
                            bolt += 1
            n = SS * SS
            if not tile_on:
                # Foreground layer only: white bolt on transparent.
                row += bytes([255, 255, 255, round(255 * bolt / n)])
                continue
            if tile == 0:
                row += bytes([0, 0, 0, 0])
                continue
            a = bolt / tile
            col = [round(bg[k] * (1 - a) + 255 * a) for k in range(3)]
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
    write("web/icons/Icon-192.png", render(192, 0.62, 0.22, False))
    write("web/icons/Icon-512.png", render(512, 0.62, 0.22, False))
    # Maskable: full-bleed background, bolt inside the 80% safe zone.
    write("web/icons/Icon-maskable-192.png", render(192, 0.5, 0, True))
    write("web/icons/Icon-maskable-512.png", render(512, 0.5, 0, True))
    write("web/favicon.png", render(64, 0.66, 0.22, False))
    # Source for Android launcher icons (Capacitor assets / Android Studio Image Asset).
    write("mobile/resources/icon.png", render(1024, 0.5, 0, True))
    # Android launcher icons (legacy square/round + adaptive foreground layer).
    res = "mobile/android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        write(f"{res}/mipmap-{density}/ic_launcher.png", render(px, 0.62, 0.22, False))
        write(f"{res}/mipmap-{density}/ic_launcher_round.png", render(px, 0.58, 0.5, False))
        # Adaptive foreground is 108dp with a 66dp safe zone: keep the bolt inside it.
        write(f"{res}/mipmap-{density}/ic_launcher_foreground.png", render(px * 108 // 48, 0.42, 0, True, tile_on=False))
