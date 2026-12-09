import 'dart:convert';

// The seeded fuzz draw (spec 5.3). FSRS adds a little random spread to Review
// intervals; here the random number comes from the card id and the review-log
// id, so replaying the same log gives the same due dates on every device and
// after a backup import. Only 32-bit unsigned arithmetic is used, written so
// that no intermediate value passes 2^53: browsers run Dart ints as doubles.

const int _mask32 = 0xffffffff;

/// `a * b` modulo 2^32, as JavaScript's Math.imul (unsigned result).
int imul32(int a, int b) {
  a &= _mask32;
  b &= _mask32;
  final low = (a & 0xffff) * b; // < 2^48
  final high = (((a >>> 16) * b) & 0xffff) << 16; // < 2^32
  return (low + high) & _mask32;
}

/// FNV-1a (32-bit) over the UTF-8 bytes of [cardId], a NUL byte, then
/// [reviewLogId].
int fuzzSeed(String cardId, String reviewLogId) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode('$cardId\u0000$reviewLogId')) {
    hash = imul32(hash ^ byte, 0x01000193);
  }
  return hash;
}

/// One step of mulberry32 from [seed], as a number in [0, 1).
double _mulberry32(int seed) {
  var t = (seed + 0x6d2b79f5) & _mask32;
  t = imul32(t ^ (t >>> 15), t | 1);
  t = t ^ ((t + imul32(t ^ (t >>> 7), t | 61)) & _mask32);
  return ((t ^ (t >>> 14)) & _mask32) / 4294967296;
}

/// The fuzz draw in [0, 1) for one review of one card.
double fuzzDraw(String cardId, String reviewLogId) => _mulberry32(fuzzSeed(cardId, reviewLogId));
