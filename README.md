# windows-game-controller-monitor

Application Flutter (Windows) qui affiche, sous forme de cartes, le niveau de batterie des manettes connectées en USB, en Bluetooth ou via l'adaptateur Xbox Wireless. Elle s'appuie sur Windows.Gaming.Input et DevQuery, appelées en FFI depuis Dart.

Ses réglages (estimation de la batterie Xbox en USB, démarrage avec Windows, icône de notification) sont enregistrés dans `%APPDATA%\GameControllerMonitor\preferences.json`, et un installateur Inno Setup est prêt pour l'installer dans Programmes.

- Code : [`game_controller_monitor/`](game_controller_monitor/)
- Documentation : [`docs/`](docs/README.md)
