# Compiler et packager l'application

La compilation passe par Flutter : `flutter build windows` compile le code Dart, puis appelle CMake et Visual Studio pour le runner natif et `devquery_forwarder.dll`. Le packaging passe par Inno Setup, qui transforme le dossier compilé en `setup.exe`. Le script `installer/build_installer.ps1` enchaîne les deux.

## Prérequis (une seule fois)

| Outil | Installation | Rôle |
|---|---|---|
| Flutter SDK | <https://docs.flutter.dev/get-started/install/windows> | Compilation Dart, pilotage du build |
| Visual Studio 2022 ou plus récent, charge de travail « Développement Desktop en C++ » | Visual Studio Installer | Compilateur C++, CMake |
| Inno Setup 6 | `winget install JRSoftware.InnoSetup` | Création de l'installateur |

`flutter doctor` doit afficher une coche verte sur « Visual Studio ».

## Compiler et packager

Depuis le dossier `game_controller_monitor` :

```powershell
powershell -ExecutionPolicy Bypass -File .\installer\build_installer.ps1
```

`-ExecutionPolicy Bypass` est nécessaire si Windows bloque l'exécution des scripts, ce qui est le réglage par défaut. Résultat :

```
build\installer\GameControllerMonitor-<version>-setup.exe
```

C'est le seul fichier à distribuer. Il installe l'application dans `Program Files`, avec raccourci et désinstalleur (détails dans [installation.md](installation.md)).

### Ce que fait le script

1. `flutter build windows --release`, qui produit `build\windows\x64\runner\Release\` : `GameControllerMonitor.exe`, `flutter_windows.dll`, `devquery_forwarder.dll` et le dossier `data`.
2. `ISCC.exe /DAppVersion=<version> installer\GameControllerMonitor.iss`, qui empaquette ce dossier avec le runtime Visual C++.

Si Inno Setup est installé ailleurs que dans son dossier par défaut, ajoutez `-InnoSetupCompiler "C:\chemin\ISCC.exe"`.

### Compiler sans installateur

```powershell
flutter build windows --release
```

Le dossier `build\windows\x64\runner\Release\` est alors autonome : il se lance tel quel, ou se copie ailleurs en entier (l'exécutable seul ne fonctionne pas). Sur un PC sans le runtime Visual C++, il faut y ajouter `msvcp140.dll`, `vcruntime140.dll` et `vcruntime140_1.dll`, ce que fait l'installateur.

## Version

La version se lit à un seul endroit, dans `pubspec.yaml` :

```yaml
version: 0.1.0+1
```

- `0.1.0` est la version affichée : propriétés de l'exécutable, nom de l'installateur, page « Applications installées ».
- `+1` est le numéro de build, ajouté au numéro de version technique de l'exécutable (`0.1.0.1`).

Avant une nouvelle version, modifiez cette ligne, puis relancez le script. Un installateur de version plus récente met à jour l'installation existante, sans désinstallation préalable.
