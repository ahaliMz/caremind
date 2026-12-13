/// A list that may come from the phone's copy while offline.
class Cached<T> {
  const Cached(this.value, {this.fromCache = false});

  final T value;

  /// True when the server could not be reached and this is the saved copy.
  final bool fromCache;
}
