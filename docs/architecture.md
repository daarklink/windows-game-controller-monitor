# Architecture

L'application affiche, sous forme de cartes, le niveau de batterie des manettes connectées. Elle est découpée en trois couches, de la plus stable à la plus dépendante de la plateforme :

| Couche | Dossier | Dépend de | Rôle |
|---|---|---|---|
| Interface | `lib/widgets`, `lib/presentation`, `lib/app` | Flutter, `core` | Afficher les manettes, relier le cycle de vie de la fenêtre à la surveillance |
| Métier | `lib/core` (hors `windows`) | Dart pur | Modèles, pattern observer, identité USB ⇄ Bluetooth, ordonnancement des rafraîchissements |
| Plateforme | `lib/core/windows` | `dart:ffi`, API Windows | Lire les manettes (Windows.Gaming.Input) et recevoir les notifications système (DevQuery) |

`lib/core` n'importe jamais Flutter : la logique se teste sans interface et pourra être réutilisée telle quelle par une version Linux ou par l'icône de la barre des tâches.

## Schéma d'ensemble

```mermaid
flowchart TB
    subgraph UI["Interface (Flutter)"]
        WVB["WindowVisibilityBinding<br/>(AppLifecycleListener)"]
        VM["ControllersViewModel<br/>ChangeNotifier + ControllerObserver"]
        Page["DashboardPage"] --> Grid["ControllerGrid"] --> Card["ControllerCard"]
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

    WVB -- "require / release" --> Demand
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
| `monitoring/MonitoringDemand` | Démarrer ou arrêter la surveillance selon ses consommateurs (fenêtre, plus tard icône de notification) |
| `platform/ControllerPlatform` | Contrat à implémenter par chaque système d'exploitation |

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

### Interface

| Fichier | Contenu |
|---|---|
| `app/app_services.dart` | Point de composition : crée et relie les services |
| `app/platform_selection.dart` | Choix de l'implémentation selon l'OS |
| `presentation/controllers_view_model.dart` | Observateur côté UI, `ChangeNotifier` |
| `presentation/window_visibility_binding.dart` | Fenêtre réduite : arrêt de la surveillance |
| `presentation/controller_brand.dart` | Libellé, logo et couleur par famille |
| `widgets/controller_card.dart` | La carte d'une manette |
| `widgets/brand_widgets.dart` | Logo et titre |
| `widgets/connection_widgets.dart` | Badge de connexion avec infobulle |
| `widgets/battery_widgets.dart` | Pourcentage, jauge, état de charge |
| `widgets/controller_grid.dart` | Grille de cartes et état vide |
| `widgets/dashboard_page.dart` | Page principale |

## Arborescence

```
game_controller_monitor/
├── lib/
│   ├── main.dart
│   ├── app/                    composition, thème, choix de plateforme
│   ├── presentation/           view model, cycle de vie, marques
│   ├── widgets/                widgets regroupés par type
│   └── core/                   Dart pur
│       ├── catalog/
│       ├── identity/
│       ├── models/
│       ├── monitoring/
│       ├── observer/
│       ├── platform/           contrat ControllerPlatform
│       ├── state/
│       └── windows/            implémentation Windows (FFI)
│           ├── battery/
│           ├── devquery/
│           ├── ffi/
│           ├── signals/
│           └── winrt/
├── test/
│   ├── core/                   identité, registre, catalogue, moniteur
│   └── widgets/                tableau de bord
└── windows/
    └── devquery_forwarder/     relais natif de 10 lignes (voir choix techniques)
```
