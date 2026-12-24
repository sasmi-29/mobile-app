class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  static String next(String prefix) {
    _counter++;
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return '${prefix}_${ts}_$_counter';
  }
}
