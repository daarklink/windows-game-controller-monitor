# Choix techniques

## 1. Windows.Gaming.Input plutôt que XInput

XInput (`XInputGetBatteryInformation`) ne renvoie que quatre niveaux (vide, faible, moyen, plein) et, en USB, se contente de « filaire » sans niveau. L'application utilise donc **Windows.Gaming.Input** (WGI), l'API WinRT qui lui succède :

- `RawGameController.RawGameControllers` liste toutes les manettes : Xbox sur tous les transports (USB/GIP, Bluetooth, adaptateur Xbox Wireless) et les manettes HID (DualShock 4, DualSense, Switch Pro…) ;
- `IGameControllerBatteryInfo.TryGetBatteryReport()` renvoie un `BatteryReport` avec la capacité restante et la capacité pleine charge **en milliwattheures**, d'où un pourcentage réel, y compris en USB, ainsi que l'état de charge (en charge, sur batterie, chargée, sans batterie).

`RawGameController` est préféré à `Gamepad` car il couvre aussi les manettes non Xbox et expose `HardwareVendorId` / `HardwareProductId`, utilisés pour identifier le modèle.

## 2. WinRT en FFI pur, sans code généré

WinRT repose sur COM : un objet est un pointeur vers une table de fonctions (vtable). `ComObject` appelle une méthode par son **numéro d'emplacement** dans cette table, relevé dans les en-têtes du SDK Windows (`windows.gaming.input.h`, `windows.devices.power.h`) et regroupé dans `winrt_interfaces.dart`. Comme tous les accesseurs WinRT ont la forme `HRESULT get_X(this, T* out)`, six méthodes génériques (`getInt32`, `getUint16`, `getBoolean`, `getString`, `getObject`…) suffisent.

Les liaisons sont écrites à la main plutôt que de dépendre de `package:win32` ou des paquets `windows_*` (projet WinRT archivé) : moins de 300 lignes, et chaque appel système reste lisible et vérifiable.

`ComScope` joue pour les objets COM le rôle de l'`Arena` de `package:ffi` : tout objet obtenu pendant une lecture est libéré (`Release`) à la fin de celle-ci, ce qui évite les fuites sans disséminer de `try/finally`.

Le runner Flutter initialise COM en mode STA sur le thread principal ; `RoInitialize` renvoie alors `RPC_E_CHANGED_MODE`, ce qui est accepté : les objets WGI sont « agiles » et utilisables depuis n'importe quel appartement.

## 3. Observer piloté par des événements, sans balayage périodique

### Le pattern

`ControllerRegistry` (sujet, via le mixin `ControllerSubject`) détient l'état et le compare à chaque nouvel instantané (`ControllerDiff`). Les observateurs (`ControllerObserver`) ne sont notifiés **que si quelque chose a changé** : connexion, déconnexion, ou modification du niveau, de l'état de charge ou du mode de connexion. Un instantané identique ne produit aucune notification et donc aucune reconstruction de l'interface.

### D'où viennent les événements

WGI n'expose **aucun événement de changement de batterie**. Ses événements de connexion (`RawGameControllerAdded`) exigent par ailleurs un délégué COM appelé depuis un thread quelconque, avec une valeur de retour synchrone : impossible avec les callbacks Dart (`NativeCallable.listener` ne renvoie rien, `isolateLocal` refuse les autres threads).

Les notifications viennent donc de **DevQuery** (`DevCreateObjectQuery`), le moteur natif de `DeviceWatcher`, dont le callback ne renvoie rien et convient à `NativeCallable.listener`. Deux requêtes vivantes sont ouvertes :

| Signal | Requête | Déclenché quand |
|---|---|---|
| `controllerArrivals` | interfaces activées de classe HID ou Xbox GIP (USB) | une manette est branchée, débranchée, allumée ou éteinte |
| `bluetoothBatteryLevels` | périphériques ayant la propriété `{104EA319-…} 2` | Windows met à jour le niveau de batterie Bluetooth (celui des Paramètres) |

Le callback sert de **simple réveil** : ses données sont libérées dès son retour, avant que Dart ne s'exécute. Sur réveil, `RefreshScheduler` attend 300 ms que la rafale se calme, relit l'état via WGI, puis relit une seconde fois 2 s plus tard, car WGI met à jour sa propre liste de manière asynchrone et peut être en retard sur la notification. Ce sont des minuteries ponctuelles déclenchées par un événement, pas une boucle.

### Le relais natif `devquery_forwarder.dll`

DevQuery « épingle » le module qui contient le callback (`GetModuleHandleEx`) et échoue avec `ERROR_MOD_NOT_FOUND` si l'adresse n'appartient à aucun module, ce qui est le cas des trampolines générés par `NativeCallable`. Un relais de dix lignes C++ (`windows/devquery_forwarder`), compilé et copié à côté de l'exécutable par CMake, reçoit l'appel et le transmet au callback Dart passé en contexte. Toute la logique reste en Dart.

### La limite : USB et adaptateur Xbox Wireless

Windows ne publie de notification de batterie que pour le Bluetooth. Pour une manette en USB (qui se recharge) ou via l'adaptateur Xbox Wireless, aucun événement n'existe. Sans solution de repli, le pourcentage resterait figé. `FallbackRefresh` relit donc l'état **une fois par minute**, et **uniquement** :

- si au moins une manette connectée n'a pas de notification de batterie ;
- tant que la surveillance est active (fenêtre visible).

Sans manette USB, ou en Bluetooth seul, aucune minuterie ne tourne. La décision est isolée dans `ControllerPlatform.signalsBatteryChangesOver` et `FallbackRefresh` : la désactiver revient à ne plus l'appeler.

## 4. Aucune surveillance quand la fenêtre est réduite

`WindowVisibilityBinding` écoute `AppLifecycleListener` : Flutter Windows signale la fenêtre comme « masquée » quand elle est réduite. La demande `MonitoringReason.visibleWindow` est alors relâchée et `ControllerMonitor.stop()` ferme les requêtes DevQuery et annule les minuteries : plus aucun cycle CPU n'est consommé. Au retour, la surveillance redémarre et relit immédiatement l'état.

`MonitoringDemand` compte des **raisons** plutôt qu'un booléen : c'est ce qui permettra à l'icône de notification de maintenir la surveillance fenêtre réduite (voir [evolutions.md](evolutions.md)).

## 5. Relier la même manette en USB et en Bluetooth

Windows ne fournit aucun identifiant commun aux deux connexions d'une manette : `NonRoamableId` (WGI) est propre à chaque connexion, l'USB expose un numéro de série, le Bluetooth une adresse MAC, sans lien entre eux.

`ControllerIdentityResolver` déduit le lien d'un **passage de relais** : brancher le câble sur une manette Xbox connectée en Bluetooth coupe la liaison Bluetooth et ouvre une connexion USB quelques secondes plus tard (et inversement au débranchement). Si une connexion apparaît moins de 15 s après la disparition d'une autre, de même fabricant et même famille mais **de transport différent**, elles sont considérées comme la même manette physique. Le lien est mémorisé (`ControllerLinkStore`) : les bascules suivantes sont reconnues immédiatement, même au-delà de la fenêtre de 15 s.

Limites assumées :

- deux manettes identiques échangées en moins de 15 s peuvent être confondues ;
- les liens ne survivent pas au redémarrage (stockage en mémoire, voir évolutions) ;
- si le lien n'est pas établi, chaque connexion a simplement sa propre carte, ce qui correspond au comportement de repli demandé.

## 6. Distinguer le type de connexion

WGI n'indique qu'un booléen `IsWireless`. `ConnectionTypeResolver` complète :

- filaire : USB ;
- sans fil et fabricant autre que Microsoft : Bluetooth (seul transport sans fil des manettes Sony et Nintendo sur PC) ;
- sans fil et Microsoft : Microsoft attribue un identifiant produit propre aux variantes Bluetooth (`0x0B13` pour la manette Xbox Series en Bluetooth, `0x0B12` en USB). Via l'adaptateur Xbox Wireless, la manette garde son identifiant USB ; le catalogue permet donc de distinguer Bluetooth et adaptateur.

## 7. Logos et cadre légal

| Famille | Logo | Source |
|---|---|---|
| Xbox | logo Xbox | Font Awesome Free (brands), via `font_awesome_flutter` |
| PlayStation | logo PlayStation | Font Awesome Free (brands) |
| Nintendo Switch | icône générique de manette | aucun logo libre disponible |
| Autre | icône générique de manette | Font Awesome Free |

Les icônes de Font Awesome Free sont sous licence CC BY 4.0, le paquet Flutter sous MIT. **La licence couvre le dessin, pas la marque** : Xbox, PlayStation et Nintendo Switch restent des marques déposées. Leur usage pour indiquer avec quel matériel l'outil est compatible (usage dit « nominatif ») est généralement toléré pour un projet personnel non commercial, sans suggérer de partenariat. Pour une diffusion commerciale ou un store, il faudra vérifier les chartes de marque de chaque fabricant.

Simple Icons (CC0) a retiré les logos Xbox et Nintendo à la demande de leurs propriétaires, et aucune bibliothèque libre ne fournit de logo Nintendo Switch : c'est un signal clair, d'où l'icône générique en rouge Nintendo plutôt qu'un logo redessiné.

## 8. Interface

- Une carte par manette physique (`ControllerCard`), dans une grille responsive (`SliverGridDelegateWithMaxCrossAxisExtent`).
- En haut à gauche : logo dans une pastille de la couleur de la marque, marque et modèle.
- En haut à droite : badge de connexion (prise pour l'USB, Bluetooth, onde pour l'adaptateur) avec une infobulle explicative.
- En bas : pourcentage, état de charge et jauge animée, colorée selon le niveau (rouge sous 20 %, orange sous 50 %).
- `BatteryInfo` étant une classe scellée, chaque cas (niveau, sans batterie, inconnu) est traité de façon exhaustive par un `switch`.
- Thème Material 3 clair et sombre, qui suit le réglage système.
