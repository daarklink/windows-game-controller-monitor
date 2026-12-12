import 'controller_change.dart';
import 'controller_observer.dart';

/// Subject side of the observer pattern.
mixin ControllerSubject {
  final _observers = <ControllerObserver>{};

  void addObserver(ControllerObserver observer) => _observers.add(observer);

  void removeObserver(ControllerObserver observer) =>
      _observers.remove(observer);

  void publish(ControllerChange change) {
    for (final observer in List.of(_observers)) {
      change.dispatchTo(observer);
    }
  }
}
