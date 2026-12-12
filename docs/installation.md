# Installation et démarrage avec Windows

## Installer l'application comme un programme classique

L'installateur est préparé avec [Inno Setup 6](https://jrsoftware.org/isinfo.php). Il est gratuit, produit un seul `setup.exe` et gère les raccourcis, la désinstallation et la page « Applications installées » de Windows.

```powershell
winget install JRSoftware.InnoSetup      # une seule fois
cd game_controller_monitor
.\installer\build_installer.ps1
```

Le script compile la version *release*, lit la version dans `pubspec.yaml` et produit `build\installer\GameControllerMonitor-<version>-setup.exe`.

Ce que fait l'installateur (`installer/GameControllerMonitor.iss`) :

- copie tout le dossier de build (exécutable, moteur Flutter, dossier `data`, `devquery_forwarder.dll`) et le runtime Visual C++ dans `C:\Program Files\Game Controller Monitor`. L'utilisateur peut aussi choisir une installation pour lui seul, sans droits administrateur ;
- crée un raccourci dans le menu Démarrer, et en option sur le bureau ;
- inscrit le désinstalleur dans les Paramètres Windows ;
- à la désinstallation, supprime l'entrée « Démarrer avec Windows ». Les préférences de `%APPDATA%\GameControllerMonitor` sont conservées, comme le veut l'usage, pour une réinstallation.

L'`AppId` (GUID) du script ne doit jamais changer : c'est lui qui permet à Windows de reconnaître une mise à jour.

### Ce qui rend l'application installable

| Point | Mise en œuvre |
|---|---|
| Rien n'est écrit dans le dossier d'installation | Préférences dans AppData ([preferences.md](preferences.md)), aucune autre écriture |
| Nom d'exécutable propre | `GameControllerMonitor.exe` (`BINARY_NAME` dans `windows/CMakeLists.txt`) |
| Propriétés du fichier (Explorateur, Gestionnaire des tâches) | `windows/runner/Runner.rc` : nom du produit, description |
| Icône | `icons/application.ico` (16 à 256 px), intégrée à l'exécutable par `Runner.rc` (ressource `IDI_APP_ICON`, chargée aussi par la fenêtre) et reprise par l'installateur (`SetupIconFile`). Sous Windows, ce n'est pas `pubspec.yaml` qui fixe l'icône de l'application |
| Version | Lue dans `pubspec.yaml` (`version: 1.0.0+1`), reportée dans l'exécutable et l'installateur |
| Dépendances natives | `devquery_forwarder.dll` copiée par la règle `install` de CMake dans le dossier de build |
| Runtime Visual C++ | `msvcp140.dll`, `vcruntime140.dll` et `vcruntime140_1.dll` copiées depuis la machine de build à côté de l'exécutable, comme le recommande la documentation Flutter |

### Reste à faire

- **Signature** : sans certificat de signature de code, SmartScreen avertit au premier lancement de l'installateur. Signer `GameControllerMonitor.exe` puis le `setup.exe` (`signtool`, directive `SignTool` d'Inno Setup).
- **Alternative MSIX** : nécessaire pour le Microsoft Store. Le paquet `msix` génère le paquet depuis `pubspec.yaml`. Attention : une application MSIX ne peut pas écrire la clé `Run` ; le démarrage avec Windows passe alors par l'extension `windows.startupTask` du manifeste et l'API `StartupTask`. Seule `WindowsStartupRegistration` serait à remplacer, derrière l'interface `StartupRegistration`.

## Démarrer avec Windows

La case « Démarrer avec Windows » ajoute la valeur `GameControllerMonitor` dans :

```
HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run
"C:\Program Files\Game Controller Monitor\GameControllerMonitor.exe" --background
```

- C'est la liste de démarrage propre à l'utilisateur. Elle ne demande aucun droit administrateur et apparaît dans l'onglet « Démarrage » du Gestionnaire des tâches, où l'utilisateur peut la désactiver.
- Elle est écrite en FFI (`RegSetKeyValueW` / `RegDeleteKeyValueW`, `advapi32.dll`) par `WindowsStartupRegistration`.
- Elle est réappliquée à chaque lancement : si l'application a été déplacée ou réinstallée ailleurs, l'entrée pointe de nouveau vers le bon exécutable.
- En développement, l'entrée pointe vers l'exécutable de `build\…\Debug` qui l'a créée.

### Lancement en arrière-plan (`--background`)

1. Le runner natif (`windows/runner/main.cpp`) détecte l'argument et **n'affiche pas** la fenêtre après la première image.
2. `main.dart` lit l'argument (`LaunchOptions`) et applique `BackgroundStart` :
   - icône de notification active : la fenêtre reste masquée, l'icône permettra de l'ouvrir ;
   - sinon : la fenêtre est réduite dans la barre des tâches, sans prendre le focus. Une fenêtre masquée sans icône serait inaccessible.
3. **Aucune surveillance tant que l'utilisateur n'a pas ouvert la fenêtre.** Pour une fenêtre démarrée réduite, l'intégration Windows de Flutter signale l'état `inactive`, comme si elle était affichée. `WindowVisibilityBinding` ignore donc les états jusqu'au premier `resumed`, c'est-à-dire jusqu'à ce que la fenêtre reçoive le focus. Ce comportement a été vérifié sur le système : fenêtre réduite, aucune requête DevQuery ouverte.

La fenêtre est pilotée par `WindowsAppWindow` (`user32.dll` : `FindWindowExW` filtré sur le processus courant, `ShowWindow`), derrière l'interface `AppWindow` que l'icône de notification réutilisera pour masquer et restaurer la fenêtre.
