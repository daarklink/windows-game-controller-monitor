# windows-game-controller-monitor
<img width="1266" height="713" alt="Capture d&#39;écran 2026-12-12 235202" src="https://github.com/user-attachments/assets/99ac2003-dda2-46f9-94d7-96eb2b0f1c55" />
<img width="1266" height="713" alt="Capture d&#39;écran 2026-12-12 235127" src="https://github.com/user-attachments/assets/4e965234-ad75-4355-9070-4d9d0b045f10" />


## A propos

Application Flutter pour Windows qui affiche, sous forme de cartes, le niveau de batterie des manettes connectées en USB, en Bluetooth ou via l'adaptateur Xbox Wireless. Elle permet aussi d'afficher dans la barre des tâches, une icône pour suivre la batterie restante en temps réelle. Elle s'appuie sur Windows.Gaming.Input et DevQuery, appelées en FFI depuis Dart.

Ses réglages (estimation de la batterie Xbox en USB, démarrage avec Windows, icône de notification) sont enregistrés dans `%APPDATA%\GameControllerMonitor\preferences.json`, et un installateur Inno Setup est prêt pour l'installer dans Programmes.

- Code : [`game_controller_monitor/`](game_controller_monitor/)
- Documentation : [`docs/`](docs/README.md)

## Fonctionnalités 
| Fonctionnalité | État | Détail |
|---|---|---|
| Liste des manettes connectées (cartes) | ✅ Fait | Logo de la marque, modèle, badge de connexion avec infobulle, niveau de batterie avec jauge |
| Détection Xbox, PlayStation, Switch, autres | ✅ Fait | Identification par identifiants USB/HID ; icône générique pour Nintendo (pas de logo libre) |
| Connexion USB et Bluetooth | ✅ Fait | Vérifié sur une manette Xbox Series |
| Adaptateur Xbox Wireless | 🟡 Partiel | Pris en charge dans le code, pas encore testé sur le matériel |
| Batterie Xbox en Bluetooth | ✅ Fait | Mesure GATT, celle des Paramètres Windows, au lieu du faux 10 % de Windows.Gaming.Input |
| Batterie Xbox en USB | ✅ Fait | Dernière mesure Bluetooth quand la manette ne se recharge pas, sinon niveau approximatif (4 paliers) |
| Batterie Xbox en USB pendant la recharge | 🟡 Partiel | Niveau approximatif seulement : le protocole USB ne transmet que 4 paliers |
| Batterie PlayStation et Switch | ⬜ À faire | Windows ne fournit pas le niveau ; à lire dans les rapports HID de chaque modèle |
| Lien USB ⇄ Bluetooth d'une même manette | 🟡 Partiel | Déduit au changement de connexion (fenêtre de 15 s) ; liens non conservés au redémarrage |
| Mise à jour sur événements, sans balayage | ✅ Fait | Notifications système (DevQuery) ; vérification toutes les minutes seulement pour l'USB et l'adaptateur |
| Pas de surveillance fenêtre réduite | ✅ Fait | Sauf quand l'icône de notification est active, puisqu'elle affiche les niveaux |
| Page Paramètres | ✅ Fait | Fichier JSON dans `%APPDATA%\GameControllerMonitor`, documenté ; lien vers le fichier dans l'Explorateur |
| Réglage de l'estimation USB Xbox | ✅ Fait | Désactivé : niveau approximatif transmis par la manette |
| Démarrer avec Windows | ✅ Fait | Lancement en arrière-plan, sans fenêtre ni bouton dans la barre des tâches |
| Icône de notification par manette | ✅ Fait | Batterie remplie avec pourcentage, infobulle, menu Ouvrir / Quitter ; icône de l'application sans manette. Vérifié sans manette connectée, à confirmer avec une vraie manette |
| Fermeture vers la zone de notification | ✅ Fait | La croix range l'application ; « Quitter » dans le menu de l'icône la ferme |
| Instance unique | ✅ Fait | Relancer l'application ramène la fenêtre existante |
| Icône de l'application | ✅ Fait | Exécutable, fenêtre et installateur |
| Installateur (Programmes) | 🟡 Partiel | Script Inno Setup prêt ; correction du runtime Visual C++ à valider en relançant la compilation |
| Avertissement de batterie faible | ⬜ À faire | Notification Windows sous un seuil configurable dans les Paramètres |
| Message d'aide Windows 11 | ⬜ À faire | Expliquer au premier lancement comment épingler les icônes, que Windows 11 range dans le menu masqué |
| Détail par manette dans le menu de l'icône | ⬜ À faire | Modèle, connexion et précision de la mesure dans le menu contextuel |
| Historique et autonomie restante | ⬜ À faire | Estimation à partir de l'évolution du niveau |
| Liens USB ⇄ Bluetooth conservés | ⬜ À faire | Les enregistrer dans AppData, à côté des préférences |
| Signature de l'exécutable | ⬜ À faire | Évite l'avertissement SmartScreen au premier lancement de l'installateur |
| Version Linux | ⬜ À faire | Prévue dans l'architecture : `lib/core/linux`, lecture via `/sys/class/power_supply` et udev |

Légende : ✅ fait, 🟡 partiel, ⬜ à faire.

## Installation
### Méthode automatique

Pour installer l'application :
- [Télécharger la dernière version](https://github.com/daarklink/windows-game-controller-monitor/releases/latest) de l'installateur `GameControllerMonitor-x.x.x-setup.exe`.
- Exécuter l'installateur.
Windows affichera sûrement un avertissement car l'application n'est pas encore signée.
- Compléter l'installation
- L'application est installée dans `C:\Programmes Files\Game Controller Monitor` par défaut, il est possible de modifier l'emplacement dans l'installateur.

  ## Construction à partir du code source

  ### Prérequis

- Windows 10 (version 1809) ou plus récent
- [Flutter](https://docs.flutter.dev/get-started/install/windows)
- [Visual Studio 2022](https://visualstudio.microsoft.com/) ou plus récent, avec la charge de travail **« Développement Desktop en C++ »**
- [Inno Setup 6](https://jrsoftware.org/isinfo.php), seulement pour produire l'installateur : `winget install JRSoftware.InnoSetup`

Vérifiez l'installation avec `flutter doctor` : les lignes « Flutter » et « Visual Studio » doivent être cochées.

### Récupérer le code

```powershell
git clone https://github.com/daarklink/windows-game-controller-monitor.git
cd windows-game-controller-monitor/game_controller_monitor
flutter pub get
```

### Lancer en développement

```powershell
flutter run -d windows
flutter test
```

### Compiler

```powershell
flutter build windows --release
```

L'application compilée se trouve dans `build\windows\x64\runner\Release\`. Ce dossier se lance tel quel ou se copie ailleurs, **en entier** : l'exécutable seul ne fonctionne pas.

### Produire l'installateur

```powershell
powershell -ExecutionPolicy Bypass -File .\installer\build_installer.ps1
```

Le script compile la version release, puis crée `build\installer\GameControllerMonitor-<version>-setup.exe`. Ce fichier installe l'application dans `Program Files` avec un raccourci dans le menu Démarrer et un désinstalleur.

### Version

La version est définie dans `pubspec.yaml` (`version: 0.1.0+1`) : modifiez cette ligne avant de produire un nouvel installateur. Un installateur plus récent met à jour l'installation existante.

Plus de détails : [docs/compilation.md](docs/compilation.md).

  ## Désinstallation
  La manière la plus simple de désinstaller l'application est de se rendre dans les paramètres de Windows, puis dans `Applications > Applications installées` et de chercher dans la liste `GameControllerMonitor` puis de cliquer sur `Désinstaller`.

  *Note les données de l'application ne seront pas supprimées automatiquement.*

  Pour supprimer les données de l'application, se rendre dans `C:\Users\axelm\AppData\Roaming` et supprimer le dossier `GameControllerMonitor`.

  ## Usage de l'IA générative
  L'IA générative a été utilisée pour réaliser ce projet, notamment pour écrire du code, de la documentation et créer des visuels et icônes.
