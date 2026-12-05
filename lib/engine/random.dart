// Seeded randomness and ordering helpers, ported 1:1 from app/session.js.
//
// All arithmetic stays within 32 bits and multiplies are done in 16-bit
// halves, so the numbers are the same in the Android app (64-bit ints) and
// the web build (where Dart ints are JavaScript numbers).

const _mask = 0xFFFFFFFF;

/// JavaScript's Math.imul, as an unsigned 32-bit result.
int imul32(int a, int b) {
  final ah = (a >>> 16) & 0xFFFF, al = a & 0xFFFF;
  final bh = (b >>> 16) & 0xFFFF, bl = b & 0xFFFF;
  final high = ((ah * bl + al * bh) & 0xFFFF) * 0x10000;
  return (al * bl + high) % 0x100000000;
}

/// JavaScript's `x >>> 0` for any whole number (also above 32 bits).
int toUint32(int x) => x % 0x100000000;

/// A seeded generator of numbers in [0, 1) (mulberry32), the same sequence as
/// the web app's `rng(seed)`.
double Function() rng(int seed) {
  var a = toUint32(seed);
  return () {
    a = (a + 0x6D2B79F5) % 0x100000000;
    var t = a;
    t = imul32(t ^ (t >>> 15), t | 1);
    t = (t ^ ((t + imul32(t ^ (t >>> 7), t | 61)) % 0x100000000)) & _mask;
    return ((t ^ (t >>> 14)) & _mask) / 4294967296;
  };
}

/// A shuffled copy of [list] (Fisher-Yates, as the web app does it).
List<T> shuffle<T>(Iterable<T> list, double Function() rand) {
  final a = [...list];
  for (var i = a.length - 1; i > 0; i--) {
    final j = (rand() * (i + 1)).floor();
    final x = a[i];
    a[i] = a[j];
    a[j] = x;
  }
  return a;
}

/// A sorted copy that keeps equal items in their order, as JavaScript's sort
/// does (Dart's List.sort does not promise that).
List<T> stableSorted<T>(Iterable<T> list, int Function(T, T) compare) {
  final indexed = [for (final (i, x) in list.indexed) (i, x)];
  indexed.sort((p, q) {
    final c = compare(p.$2, q.$2);
    return c != 0 ? c : p.$1.compareTo(q.$1);
  });
  return [for (final p in indexed) p.$2];
}

/// Compares numbers as a JavaScript sort callback returning `a - b` would.
int byNumber(num a, num b) => a < b ? -1 : (a > b ? 1 : 0);

/// Length in code points, as JavaScript's `[...s].length`.
int codePoints(String s) => s.runes.length;
