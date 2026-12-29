/// Takes the per-channel median of the last few frames, so that flicker,
/// hand shake or a momentary reflection does not decide a sticker's color
class ReadingSmoother {
  static const int _window = 7;
  final List<List<List<int>>> _frames = [];

  /// Adds nine RGB readings and returns the smoothed nine
  List<List<int>> add(List<List<int>> readings) {
    _frames.add(readings);
    if (_frames.length > _window) _frames.removeAt(0);
    return [
      for (int cell = 0; cell < readings.length; cell++)
        [
          for (int channel = 0; channel < 3; channel++)
            _median([for (final f in _frames) f[cell][channel]]),
        ],
    ];
  }

  void clear() => _frames.clear();

  static int _median(List<int> values) => (values..sort())[values.length ~/ 2];
}
