# windows-game-controller-monitor

## A propos

Application Flutter pour Windows qui affiche, sous forme de cartes, le niveau de batterie des manettes connectées en USB, en Bluetooth ou via l'adaptateur Xbox Wireless. Elle permet aussi d'afficher dans la barre des tâches, une icône pour suivre la batterie restante en temps réelle. Elle s'appuie sur Windows.Gaming.Input et DevQuery, appelées en FFI depuis Dart.

Ses réglages (estimation de la batterie Xbox en USB, démarrage avec Windows, icône de notification) sont enregistrés dans `%APPDATA%\GameControllerMonitor\preferences.json`, et un installateur Inno Setup est prêt pour l'installer dans Programmes.

- Code : [`game_controller_monitor/`](game_controller_monitor/)
- Documentation : [`docs/`](docs/README.md)

## Fonctionnalités 

## Installation
### Méthode automatique

Pour installer l'application :
- [Télécharger la dernière version](https://github.com/daarklink/windows-game-controller-monitor/releases/latest) de l'installateur `GameControllerMonitor-x.x.x-setup.exe`.
- Exécuter l'installateur.
Windows affichera sûrement un avertissement car l'application n'est pas encore signée.
- Compléter l'installation
- L'application est installée dans `C:\Programmes Files\Game Controller Monitor` par défaut, il est possible de modifier l'emplacement dans l'installateur.

  ## Construction à partir du code source

  ## Désinstallation
  La manière la plus simple de désinstaller l'application est de se rendre dans les paramètres de Windows, puis dans `Applications > Applications installées` et de chercher dans la liste `GameControllerMonitor` puis de cliquer sur `Désinstaller`.

  *Note les données de l'application ne seront pas supprimées automatiquement.*

  Pour supprimer les données de l'application, se rendre dans `C:\Users\axelm\AppData\Roaming` et supprimer le dossier `GameControllerMonitor`.

  ## Usage de l'IA générative
  L'IA générative a été utilisée pour réaliser ce projet, notamment pour écrire du code, de la documentation et créer des visuels et icônes.
