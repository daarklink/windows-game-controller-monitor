# Documentation

- [Architecture](architecture.md) : couches, schémas, responsabilités de chaque classe, arborescence.
- [Choix techniques](choix-techniques.md) : API Windows utilisées, pattern observer piloté par événements, lien USB ⇄ Bluetooth, logos.
- [Évolutions](evolutions.md) : icône de notification, version Linux, améliorations prévues.

## Lancer le projet

```powershell
cd game_controller_monitor
flutter pub get
flutter run -d windows
flutter test
```

Prérequis : Windows 10 (1809) ou plus récent, Visual Studio avec la charge de travail « Développement Desktop en C++ » (nécessaire au build Flutter Windows et au relais `devquery_forwarder`).
