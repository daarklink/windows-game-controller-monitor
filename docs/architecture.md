# Architecture

L'application affiche, sous forme de cartes, le niveau de batterie des manettes connectées. Elle est découpée en trois couches, de la plus stable à la plus dépendante de la plateforme :

| Couche | Dossier | Dépend de | Rôle |
|---|---|---|---|
| Interface | `lib/widgets`, `lib/presentation`, `lib/app` | Flutter, `core` | Afficher les manettes, relier le cycle de vie de la fenêtre à la surveillance |
| Métier | `lib/core` (hors `windows`) | Dart pur | Modèles, pattern observer, identité USB ⇄ Bluetooth, ordonnancement des rafraîchissements, préférences |
| Plateforme | `lib/core/windows` | `dart:ffi`, API Windows | Lire les manettes (Windows.Gaming.Input), recevoir les notifications système (DevQuery), dossier AppData, démarrage avec Windows, fenêtre native |

`lib/core` n'importe jamais Flutter : la logique se teste sans interface et pourra être réutilisée telle quelle par une version Linux ou par l'icône de la barre des tâches.

## Schéma d'ensemble

```mermaid
flowchart TB
    subgraph UI["Interface (Flutter)"]
        WVB["WindowVisibilityBinding<br/>(AppLifecycleListener)"]
        VM["ControllersViewModel<br/>ChangeNotifier + ControllerObserver"]
        Page["DashboardPage"] --> Grid["ControllerGrid"] --> Card["ControllerCard"]
        Page -- "⚙" --> Settings["SettingsPage<br/>SettingsViewModel"]
        Tray["NotificationAreaTrayIcon<br/>+ BatteryIconPainter"]
        Card --> Logo["ControllerBrandLogo"]
        Card --> Badge["ConnectionBadge"]
        Card --> Battery["BatteryPanel"]
    end

    subgraph Core["lib/core : métier, Dart pur"]
        Demand["MonitoringDemand"]
        Monitor["ControllerMonitor"]
        Scheduler["RefreshScheduler"]
        Fallback["FallbackRefresh"]
        Builder["ControllerSnapshotBuilder"]
        Identity["ControllerIdentityResolver"]
        Registry["ControllerRegistry<br/>(ControllerSubject)"]
        Platform[["ControllerPlatform<br/>(interface)"]]
        Prefs["Preferences<br/>+ PreferencesStore (JSON)"]
    end

    subgraph Win["lib/core/windows : FFI"]
        WinPlatform["WindowsControllerPlatform"]
        Corrected["CorrectedBatterySource<br/>+ BatteryCorrector"]
        BtReader["BluetoothBatteryReader<br/>(DevGetObjects)"]
        Source["WgiControllerSource"]
        Mapper["RawGameControllerMapper"]
        Signals["WindowsChangeSignals<br/>(DeviceQuery)"]
    end

    subgraph OS["Windows"]
        WGI["Windows.Gaming.Input<br/>(combase.dll, WinRT)"]
        DQ["DevQuery<br/>(cfgmgr32.dll)"]
        Fwd["devquery_forwarder.dll"]
    end

    Settings -- "setXxx()" --> Prefs
    Prefs -. "estimateXboxUsbBattery" .-> Corrected
    WVB -- "require / release" --> Demand
    Tray -- "require / release (trayIcon)" --> Demand
    VM --> Tray
    Tray -- "canal notify_icons" --> Host["NotifyIconHost (C++)<br/>Shell_NotifyIcon"]
    Demand -- "start / stop" --> Monitor
    Monitor --> Scheduler
    Monitor --> Fallback
    Monitor --> Builder --> Identity
    Monitor -- "apply(snapshot)" --> Registry
    Registry -- "onControllerConnected / Updated / Disconnected" --> VM
    VM --> Page
    Monitor --> Platform
    WinPlatform -. implémente .-> Platform
    WinPlatform --> Corrected --> Source --> Mapper
    Corrected --> BtReader --> DQ
    WinPlatform --> Signals
    Source -- "vtables COM" --> WGI
    Signals --> DQ
    DQ -- "callback (thread pool)" --> Fwd -- "NativeCallable.listener" --> Signals
```

Le détail des préférences (fichier, liaisons vers le démarrage Windows et l'icône de notification) est dans [preferences.md](preferences.md).

## Déroulé d'une mise à jour

Exemple : Windows met à jour le niveau de batterie Bluetooth d'une manette Xbox.

```mermaid
sequenceDiagram
    participant DQ as DevQuery (Windows)
    participant Sig as DeviceQuerySignal
    participant Sch as RefreshScheduler
    participant Mon as ControllerMonitor
    participant WGI as CorrectedBatterySource
    participant Reg as ControllerRegistry
    participant VM as ControllersViewModel

    DQ->>Sig: propriété « batterie Bluetooth » modifiée
    Sig->>Sch: request()
    Note over Sch: 300 ms pour regrouper une rafale,<br/>puis confirmation à +2 s
    Sch->>Mon: refresh
    Mon->>WGI: readConnections()
    Note over WGI: liste WGI, puis niveau GATT<br/>lu dans la propriété Bluetooth
    WGI-->>Mon: connexions corrigées
    Mon->>Reg: apply(snapshot)
    Reg->>Reg: ControllerDiff : rien n'a changé ? silence
    Reg->>VM: onControllerUpdated(manette)
    VM->>VM: notifyListeners() : seule la grille se reconstruit
```

## Responsabilités

### Métier (`lib/core`)

| Classe | Responsabilité |
|---|---|
| `models/*` | Valeurs immuables : `GameController`, `ControllerConnection`, `ControllerModel`, `BatteryInfo` (classe scellée : niveau, sans batterie, inconnu), `ConnectionType` |
| `catalog/ControllerCatalog` | Identifier la famille (Xbox, PlayStation, Nintendo, autre) et le modèle à partir des identifiants USB/HID |
| `observer/ControllerObserver` | Contrat de l'observateur : connexion, mise à jour, déconnexion |
| `observer/ControllerSubject` | Côté sujet : abonnement et diffusion |
| `observer/ControllerChange` | Changement typé qui sait se distribuer à un observateur |
| `state/ControllerDiff` | Calculer les changements entre deux instantanés |
| `state/ControllerRegistry` | Détenir l'état courant et publier les changements |
| `identity/ControllerIdentityResolver` | Rattacher les connexions USB et Bluetooth d'une même manette |
| `identity/ControllerLinkStore` | Mémoriser les liens appris |
| `monitoring/ControllerSnapshotBuilder` | Transformer les connexions en manettes physiques |
| `monitoring/RefreshScheduler` | Regrouper les rafales de notifications |
| `monitoring/FallbackRefresh` | Rafraîchissement de secours, seulement quand aucune notification n'existe |
| `monitoring/ControllerMonitor` | Orchestrer : signaux, lecture, publication |
| `monitoring/MonitoringDemand` | Démarrer ou arrêter la surveillance selon ses consommateurs (fenêtre, icône de notification) |
| `platform/ControllerPlatform` | Contrat à implémenter par chaque système d'exploitation |
| `platform/StartupRegistration`, `AppWindow`, `FileRevealer` | Contrats : lancement à l'ouverture de session, fenêtre native, affichage d'un fichier dans le gestionnaire de fichiers |
| `preferences/Preferences` | API des réglages : lecture, `setXxx()`, notification des changements |
| `preferences/PreferenceValues` | Valeurs immuables des réglages et leurs défauts |
| `preferences/PreferencesStore`, `JsonFilePreferencesStore` | Contrat de stockage et fichier JSON (écriture atomique) |
| `preferences/PreferencesJson` | Format du fichier, voir [preferences.md](preferences.md) |
| `preferences/PreferenceBinding` | Appliquer un réglage au démarrage puis à chaque changement |

### Windows (`lib/core/windows`)

| Classe | Responsabilité |
|---|---|
| `ffi/ComObject`, `ComScope` | Appeler une méthode COM par son numéro de vtable ; libérer les objets en fin de traitement |
| `ffi/Combase`, `HString`, `Guid` | Liaisons minimales vers le runtime WinRT |
| `ffi/devquery_bindings` | Structures et fonctions de `devquery.h` |
| `winrt/WinRtRuntime` | Initialiser WinRT, obtenir une fabrique d'activation |
| `winrt/RawGameController`, `BatteryReport` | Vues en lecture seule sur les objets WinRT |
| `BatteryReportConverter` | Convertir un rapport en pourcentage et état de charge |
| `ConnectionTypeResolver` | Distinguer USB, Bluetooth et adaptateur Xbox Wireless |
| `RawGameControllerMapper` | Traduire une manette WGI en `ControllerConnection` |
| `WgiControllerSource` | Lister les manettes via Windows.Gaming.Input |
| `devquery/DeviceObjects`, `DeviceObject` | Lecture ponctuelle de propriétés de périphériques (`DevGetObjects`) |
| `battery/BluetoothBatteryReader` | Lire les niveaux GATT que Windows stocke pour les périphériques Bluetooth |
| `battery/BatteryCorrector` | Corriger les niveaux Xbox : mesure GATT en Bluetooth, dernière mesure ou niveau approximatif en USB |
| `battery/CorrectedBatterySource` | Décorer la source WGI avec ces corrections |
| `devquery/DeviceQuery` | Requête de périphériques « vivante », utilisée comme signal |
| `signals/WindowsChangeSignals` | Les deux signaux utiles : arrivée de manettes, batterie Bluetooth |
| `WindowsControllerPlatform` | Assembler le tout derrière `ControllerPlatform` |
| `storage/WindowsAppData` | Dossier `%APPDATA%\GameControllerMonitor` |
| `startup/WindowsStartupRegistration` | Clé `HKCU\…\Run` en FFI (`advapi32.dll`) |
| `window/WindowsAppWindow` | Réduire, masquer, restaurer la fenêtre (`user32.dll`) |
| `shell/WindowsFileRevealer` | Ouvrir l'Explorateur sur un fichier (`explorer.exe /select,`) |

### Interface

| Fichier | Contenu |
|---|---|
| `app/app_services.dart` | Point de composition : crée et relie les services |
| `app/platform_selection.dart` | Choix des implémentations selon l'OS |
| `app/launch_options.dart` | Arguments de lancement (`--background`) |
| `app/background_start.dart` | Réduire ou masquer la fenêtre lors d'un lancement à l'ouverture de session |
| `app/preference_effects.dart` | Effets de chaque réglage hors du fichier |
| `app/tray/tray_icon.dart` | Contrat : présence dans la zone de notification |
| `app/tray/notification_area_tray_icon.dart` | Une icône par manette, ou celle de l'application ; tient la surveillance |
| `app/tray/notify_icon_host.dart`, `method_channel_notify_icon_host.dart` | Contrat de la zone de notification native et son implémentation par canal |
| `app/tray/tray_app_icon.dart` | Chemin des icônes de l'application (thème clair ou sombre) |
| `presentation/tray/tray_entries.dart` | Quelles icônes afficher, et le texte de leur infobulle |
| `presentation/tray/battery_icon_painter.dart` | Dessin d'une batterie remplie et de son pourcentage |
| `presentation/settings_view_model.dart` | Préférences exposées à la page Paramètres |
| `presentation/controllers_view_model.dart` | Observateur côté UI, `ChangeNotifier` |
| `presentation/window_visibility_binding.dart` | Fenêtre réduite : arrêt de la surveillance |
| `presentation/controller_brand.dart` | Libellé, logo et couleur par famille |
| `widgets/controller_card.dart` | La carte d'une manette |
| `widgets/brand_widgets.dart` | Logo et titre |
| `widgets/connection_widgets.dart` | Badge de connexion avec infobulle |
| `widgets/battery_widgets.dart` | Pourcentage, jauge, état de charge |
| `widgets/controller_grid.dart` | Grille de cartes et état vide |
| `widgets/dashboard_page.dart` | Page principale, bouton Paramètres |
| `widgets/settings_page.dart` | Page Paramètres |
| `widgets/settings_widgets.dart` | Section, case à cocher enregistrée, emplacement du fichier (cliquable) |

## Arborescence

```
game_controller_monitor/
├── lib/
│   ├── main.dart
│   ├── app/                    composition, thème, choix de plateforme, lancement
│   │   └── tray/               zone de notification
│   ├── presentation/           view model, cycle de vie, marques
│   │   └── tray/               contenu et dessin des icônes de notification
│   ├── widgets/                widgets regroupés par type
│   └── core/                   Dart pur
│       ├── catalog/
│       ├── identity/
│       ├── models/
│       ├── monitoring/
│       ├── observer/
│       ├── platform/           contrats : manettes, démarrage, fenêtre, fichiers
│       ├── preferences/        réglages et fichier JSON
│       ├── state/
│       └── windows/            implémentation Windows (FFI)
│           ├── battery/
│           ├── devquery/
│           ├── ffi/
│           ├── shell/          Explorateur de fichiers
│           ├── signals/
│           ├── startup/        clé Run du registre
│           ├── storage/        dossier AppData
│           ├── window/         fenêtre native
│           └── winrt/
├── test/
│   ├── app/                    icône de notification
│   ├── core/                   identité, registre, catalogue, moniteur, préférences
│   ├── fakes/                  doubles de test partagés
│   ├── presentation/           infobulles et dessin des icônes de notification
│   └── widgets/                tableau de bord, paramètres, cycle de vie
├── icons/                      icône de l'application, icônes de notification (thèmes clair et sombre)
├── installer/                  installateur Inno Setup (voir installation.md)
└── windows/
    ├── devquery_forwarder/     relais natif de 10 lignes (voir choix techniques)
    └── runner/                 option --background, instance unique, zone de notification (notify_icon_host)
```
