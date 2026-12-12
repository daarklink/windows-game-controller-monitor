import 'preference_values.dart';
import 'preferences.dart';

/// Applies one preference to the system: at once, then whenever it changes.
///
/// Applying at start-up also repairs drift, e.g. a start-up entry pointing
/// to an executable that has moved since.
class PreferenceBinding<T> {
  PreferenceBinding(
    this._preferences, {
    required this._select,
    required this._apply,
    bool applyNow = true,
  }) {
    _current = _select(_preferences.values);
    _preferences.addListener(_onChanged);
    if (applyNow) _apply(_current);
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
