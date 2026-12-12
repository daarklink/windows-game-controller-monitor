# Fichier de préférences

## Emplacement

```
%APPDATA%\GameControllerMonitor\preferences.json
```

soit en général `C:\Users\<utilisateur>\AppData\Roaming\GameControllerMonitor\preferences.json`. Le chemin exact s'affiche en bas de la page Paramètres. Un clic dessus ouvre l'Explorateur de fichiers sur le fichier, sélectionné (`explorer.exe /select,…`). Tant que le fichier n'existe pas, c'est son dossier qui s'ouvre, créé au besoin.

- **Pourquoi AppData** : une application installée dans `Program Files` ne peut pas écrire à côté de son exécutable sans droits administrateur. AppData est propre à chaque utilisateur, accessible en écriture et conservé lors des mises à jour et des désinstallations.
- **Pourquoi `Roaming`** : les réglages sont légers et suivent l'utilisateur d'un poste à l'autre dans un domaine. Des données propres à la machine, comme un cache ou des journaux, iraient dans `%LOCALAPPDATA%`.
- Le dossier est créé au premier enregistrement. Tant qu'aucun réglage n'a été modifié, le fichier n'existe pas et les valeurs par défaut s'appliquent.

## Format

Du **JSON**, indenté et en UTF-8 :

```json
{
  "schemaVersion": 1,
  "estimateXboxUsbBattery": true,
  "launchAtStartup": false,
  "trayIconEnabled": true
}
```

| Clé | Type | Défaut | Effet |
|---|---|---|---|
| `schemaVersion` | entier | `1` | Version du format, voir plus bas |
| `estimateXboxUsbBattery` | booléen | `true` | Manette Xbox branchée en USB sans se recharger : afficher la dernière mesure Bluetooth (« Dernière mesure Bluetooth »). À `false`, le niveau approximatif transmis par la manette est affiché (4 paliers, « ≈ ») |
| `launchAtStartup` | booléen | `false` | Lancer l'application, réduite, à l'ouverture de la session Windows |
| `trayIconEnabled` | booléen | `true` | Une icône par manette dans la zone de notification (l'icône de l'application si aucune n'est connectée). Fermer la fenêtre la range alors dans cette zone au lieu de quitter l'application |

### Pourquoi JSON

| Format | Verdict |
|---|---|
| **JSON** | Retenu. Lu et écrit par `dart:convert` sans dépendance, typé (booléens, nombres, listes), lisible et modifiable à la main |
| INI | Pas de parseur dans le SDK Dart, pas de types : tout est chaîne |
| XML | Verbeux, nécessite le paquet `xml` |
| YAML | Lecture seule dans l'écosystème Dart (`yaml`), écriture à la main |
| Registre Windows | Invisible pour l'utilisateur, non portable vers Linux |

### Règles de lecture

La lecture est **tolérante** : un fichier ne doit jamais empêcher l'application de démarrer.

- Une clé absente ou d'un mauvais type prend sa valeur par défaut.
- Une clé inconnue est ignorée. Un fichier écrit par une version plus récente reste donc lisible.
- Un fichier illisible (JSON invalide, droits insuffisants) est signalé dans les journaux et remplacé par les valeurs par défaut. Il ne sera réécrit qu'au prochain changement de réglage.

### Règles d'écriture

- Le fichier est réécrit en entier à chaque changement, dès qu'une case est cochée ou décochée.
- L'écriture est **atomique** : le contenu va dans `preferences.json.tmp`, qui est ensuite renommé. Un arrêt brutal ne laisse donc jamais de fichier tronqué.

### Faire évoluer le format

- **Ajouter un réglage** : une clé avec une valeur par défaut. Il n'est pas nécessaire de changer `schemaVersion` : les anciens fichiers, sans la clé, prennent le défaut.
- **Renommer, supprimer ou changer le sens d'une clé** : incrémenter `schemaVersion` et migrer l'ancienne valeur dans `PreferencesJson.decode`.

## Code

```mermaid
flowchart LR
    UI["SettingsPage<br/>SettingsViewModel"] -- "setLaunchAtStartup(true)…" --> P["Preferences<br/>(API)"]
    P -- "save / load" --> S[["PreferencesStore<br/>(interface)"]]
    J["JsonFilePreferencesStore"] -. implémente .-> S
    J --> C["PreferencesJson<br/>(format)"]
    J --> F[("preferences.json")]
    P -- "listeners" --> B["PreferenceBinding ×3<br/>(PreferenceEffects)"]
    B --> E1["ControllerMonitor.refresh()"]
    B --> E2["StartupRegistration"]
    B --> E3["TrayIcon"]
```

| Classe | Dossier | Responsabilité |
|---|---|---|
| `PreferenceValues` | `core/preferences` | Valeurs immuables et valeurs par défaut |
| `Preferences` | `core/preferences` | API à appeler : getters, `setXxx()`, abonnement aux changements. Enregistre puis notifie |
| `PreferencesStore` | `core/preferences` | Contrat de stockage : `load()` / `save()` |
| `JsonFilePreferencesStore` | `core/preferences` | Lecture tolérante et écriture atomique du fichier |
| `PreferencesJson` | `core/preferences` | Correspondance entre les valeurs et les clés JSON : le format, à un seul endroit |
| `PreferenceBinding` | `core/preferences` | Appliquer un réglage au système au démarrage, puis à chaque changement |
| `WindowsAppData` | `core/windows/storage` | Chemin `%APPDATA%\GameControllerMonitor` |
| `PreferenceEffects` | `app` | Ce que chaque réglage modifie hors du fichier |

Exemple d'utilisation :

```dart
final preferences = await Preferences.load(
  JsonFilePreferencesStore(WindowsAppData.preferencesFile),
);
if (preferences.trayIconEnabled) { /* … */ }
await preferences.setLaunchAtStartup(true); // écrit le fichier, puis notifie
```

Le réglage d'estimation USB n'a pas besoin de notification pour être pris en compte : `BatteryCorrector` lit `preferences.estimateXboxUsbBattery` à chaque correction. La liaison déclenche seulement `ControllerMonitor.refresh()`, pour que les cartes se mettent à jour sans attendre le prochain événement.
