import 'dart:async';

/// Serializes successive async writes so the order of disk state matches the
/// order of optimistic UI updates. Each `chain` call awaits the previous one
/// before running.
///
/// Use one instance per logical key (e.g. one for stones, one for notes).
class WriteQueue {
  Future<void> _tail = Future.value();

  Future<T> chain<T>(Future<T> Function() task) {
    final completer = Completer<T>();
    final previous = _tail;
    _tail = previous.then((_) async {
      try {
        completer.complete(await task());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
}
