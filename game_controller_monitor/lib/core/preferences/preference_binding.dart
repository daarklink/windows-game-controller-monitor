import 'preference_values.dart';
import 'preferences.dart';

/// Applies one preference to the system: at once, then whenever it changes.
///
/// Applying at start-up also repairs drift, such as a start-up entry
/// removed by hand. [applyAtStart], when given, replaces [_apply] for that
/// first time: the start-up repair may be gentler than a user's change.
class PreferenceBinding<T> {
  PreferenceBinding(
    this._preferences, {
    required this._select,
    required this._apply,
    void Function(T value)? applyAtStart,
    bool applyNow = true,
  }) {
    _current = _select(_preferences.values);
    _preferences.addListener(_onChanged);
    if (applyNow) (applyAtStart ?? _apply)(_current);
  }

  final Preferences _preferences;
  final T Function(PreferenceValues values) _select;
  final void Function(T value) _apply;
  late T _current;

  void _onChanged(PreferenceValues values) {
    final next = _select(values);
    if (next == _current) return;
    _current = next;
    _apply(next);
  }

  void dispose() => _preferences.removeListener(_onChanged);
}
