/// The four FSRS grades. The app records only Again, Hard and Good
/// (spec 5.2); Easy exists because the published test vectors use it.
enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.value);

  /// The grade as FSRS numbers it, 1 to 4.
  final int value;
}
