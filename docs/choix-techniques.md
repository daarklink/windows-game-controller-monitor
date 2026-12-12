# Choix techniques

## 1. Windows.Gaming.Input plutôt que XInput

XInput (`XInputGetBatteryInformation`) ne renvoie que quatre niveaux (vide, faible, moyen, plein) et rien du tout en Bluetooth LE. L'application liste donc les manettes avec **Windows.Gaming.Input** (WGI), l'API WinRT qui lui succède :

- `RawGameController.RawGameControllers` liste toutes les manettes : Xbox sur tous les transports (USB/GIP, Bluetooth, adaptateur Xbox Wireless) et les manettes HID (DualShock 4, DualSense, Switch Pro…) ;
- `IGameControllerBatteryInfo.TryGetBatteryReport()` renvoie un `BatteryReport` exprimé en milliwattheures avec l'état de charge (en charge, sur batterie, branchée sans charge, sans batterie).

Ces milliwattheures sont toutefois **fictives pour les manettes Xbox** : voir la section 4, qui explique pourquoi la batterie est corrigée.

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

## 4. Corriger la batterie des manettes Xbox

Mesures relevées sur une manette Xbox Series (Bluetooth LE puis USB), dont Windows affichait 88 % dans les Paramètres Bluetooth :

| Transport | Windows.Gaming.Input | XInput | Propriété Bluetooth (Paramètres) |
|---|---|---|---|
| Bluetooth LE | 100 / 1000 mWh, soit **10 %** constant | « déconnectée », niveau vide | **88 %** |
| USB | 1000 / 1000 mWh, soit **100 %**, état *Idle* | NiMH, niveau `FULL` (3 sur 4) | 88 % (déconnectée, dernière valeur) |

**En Bluetooth LE**, la collection HID lue par WGI ne contient aucun champ batterie (seulement les axes et la croix) : les 100/1000 mWh sont une valeur par défaut, pas une mesure. C'est aussi ce que lisent les outils tiers qui affichent 10 %. Le vrai niveau provient du service GATT *Battery* (`0x180F`) de la manette : Windows le lit et l'enregistre dans la propriété PnP `{104EA319-6EE2-4701-BD47-8DDBF425BBE5} 2`, celle qu'affichent les Paramètres. `BluetoothBatteryReader` la lit avec `DevGetObjects` et la rattache à la manette WGI grâce au VID/PID présent dans l'identifiant des services GATT enfants (`…_Dev_VID&02045e_PID&0b13_…`).

**En USB et via l'adaptateur Xbox Wireless**, le protocole GIP ne transmet que les quatre paliers d'XInput, que WGI convertit en capacités fictives (« plein » devient 1000/1000). Aucune API publique ne donne de pourcentage exact sur ces transports. `BatteryCorrector` applique donc :

- **USB, sans recharge** (état *Idle* ou *Discharging*) : la manette est alimentée par le câble et sa batterie ne varie pas. La dernière mesure Bluetooth du même modèle reste exacte et est réutilisée, avec la mention « Dernière mesure Bluetooth » ;
- **USB en charge, ou adaptateur** : le palier est affiché avec « ≈ » et la mention « Niveau approximatif » ;
- **Bluetooth sans mesure GATT** : « niveau non communiqué » plutôt que le faux 10 %.

Le réglage « Estimer la batterie des manettes Xbox en USB » (activé par défaut) permet de désactiver la réutilisation de la dernière mesure : le palier transmis par la manette est alors toujours affiché, comme approximatif. `BatteryCorrector` reçoit une fonction (`reuseBluetoothMeasurement`) qu'il évalue à chaque correction : le réglage s'applique sans reconstruire la plateforme.

Le rapprochement USB ⇄ Bluetooth se fait par nom de modèle, car Microsoft attribue un identifiant produit différent à chaque transport. Si plusieurs manettes du même modèle sont appairées, la mesure est ambiguë et l'application revient au niveau approximatif.

`CorrectedBatterySource` décore la source WGI : la lecture, la correction (`BatteryCorrector`, logique pure et testée) et l'accès aux propriétés Bluetooth (`BluetoothBatteryReader`) restent séparés.

## 5. Aucune surveillance quand la fenêtre est réduite

`WindowVisibilityBinding` suit l'état de `AppLifecycleListener` : Flutter Windows signale la fenêtre comme « masquée » (`hidden`) quand elle est réduite. La demande `MonitoringReason.visibleWindow` est alors relâchée et `ControllerMonitor.stop()` ferme les requêtes DevQuery et annule les minuteries : plus aucun cycle CPU n'est consommé. Au retour, la surveillance redémarre et relit immédiatement l'état.

Exception : lancée en arrière-plan à l'ouverture de session, la fenêtre démarre réduite, mais Flutter la signale `inactive`, comme une fenêtre affichée. La surveillance attend alors le premier `resumed`, quand l'utilisateur ouvre la fenêtre (voir [installation.md](installation.md)).

`MonitoringDemand` compte des **raisons** plutôt qu'un booléen : l'icône de notification tient sa propre raison (`trayIcon`), qui maintient la surveillance quand la fenêtre est masquée (section 11). Sans icône, la règle ci-dessus s'applique telle quelle.

## 6. Relier la même manette en USB et en Bluetooth

Windows ne fournit aucun identifiant commun aux deux connexions d'une manette : `NonRoamableId` (WGI) est propre à chaque connexion, l'USB expose un numéro de série, le Bluetooth une adresse MAC, sans lien entre eux.

`ControllerIdentityResolver` déduit le lien d'un **passage de relais** : brancher le câble sur une manette Xbox connectée en Bluetooth coupe la liaison Bluetooth et ouvre une connexion USB quelques secondes plus tard (et inversement au débranchement). Si une connexion apparaît moins de 15 s après la disparition d'une autre, de même fabricant et même famille mais **de transport différent**, elles sont considérées comme la même manette physique. Le lien est mémorisé (`ControllerLinkStore`) : les bascules suivantes sont reconnues immédiatement, même au-delà de la fenêtre de 15 s.

Limites assumées :

- deux manettes identiques échangées en moins de 15 s peuvent être confondues ;
- les liens ne survivent pas au redémarrage (stockage en mémoire, voir évolutions) ;
- si le lien n'est pas établi, chaque connexion a simplement sa propre carte, ce qui correspond au comportement de repli demandé.

## 7. Distinguer le type de connexion

WGI n'indique qu'un booléen `IsWireless`. `ConnectionTypeResolver` complète :

- filaire : USB ;
- sans fil et fabricant autre que Microsoft : Bluetooth (seul transport sans fil des manettes Sony et Nintendo sur PC) ;
- sans fil et Microsoft : Microsoft attribue un identifiant produit propre aux variantes Bluetooth (`0x0B13` pour la manette Xbox Series en Bluetooth, `0x0B12` en USB). Via l'adaptateur Xbox Wireless, la manette garde son identifiant USB ; le catalogue permet donc de distinguer Bluetooth et adaptateur.

## 8. Logos et cadre légal

| Famille | Logo | Source |
|---|---|---|
| Xbox | logo Xbox | Font Awesome Free (brands), via `font_awesome_flutter` |
| PlayStation | logo PlayStation | Font Awesome Free (brands) |
| Nintendo Switch | icône générique de manette | aucun logo libre disponible |
| Autre | icône générique de manette | Font Awesome Free |

Les icônes de Font Awesome Free sont sous licence CC BY 4.0, le paquet Flutter sous MIT. **La licence couvre le dessin, pas la marque** : Xbox, PlayStation et Nintendo Switch restent des marques déposées. Leur usage pour indiquer avec quel matériel l'outil est compatible (usage dit « nominatif ») est généralement toléré pour un projet personnel non commercial, sans suggérer de partenariat. Pour une diffusion commerciale ou un store, il faudra vérifier les chartes de marque de chaque fabricant.

Simple Icons (CC0) a retiré les logos Xbox et Nintendo à la demande de leurs propriétaires, et aucune bibliothèque libre ne fournit de logo Nintendo Switch : c'est un signal clair, d'où l'icône générique en rouge Nintendo plutôt qu'un logo redessiné.

## 9. Interface

- Une carte par manette physique (`ControllerCard`), dans une grille responsive (`SliverGridDelegateWithMaxCrossAxisExtent`).
- En haut à gauche : logo dans une pastille de la couleur de la marque, marque et modèle.
- En haut à droite : badge de connexion (prise pour l'USB, Bluetooth, onde pour l'adaptateur) avec une infobulle explicative.
- En bas : pourcentage, état de charge et jauge animée, colorée selon le niveau (rouge sous 20 %, orange sous 50 %). Un niveau qui n'est pas une mesure exacte porte une mention (« Niveau approximatif », « Dernière mesure Bluetooth ») dont l'infobulle explique la raison.
- `BatteryInfo` étant une classe scellée, chaque cas (niveau, sans batterie, inconnu) est traité de façon exhaustive par un `switch`.
- Thème Material 3 clair et sombre, qui suit le réglage système.

## 10. Préférences

- **Une API, un stockage.** `Preferences` est la seule classe que l'interface appelle (`setLaunchAtStartup(true)`…). Elle délègue l'écriture à un `PreferencesStore`, et le format est isolé dans `PreferencesJson`. Changer de format ou d'emplacement ne touche ni l'API ni l'interface, et les tests utilisent un stockage en mémoire.
- **JSON dans `%APPDATA%\GameControllerMonitor`**, pour rester compatible avec une installation dans `Program Files`. Le format, les règles de lecture et d'évolution sont décrits dans [preferences.md](preferences.md).
- **Enregistrer, puis appliquer.** Chaque changement est écrit immédiatement, puis les écouteurs sont notifiés. Les effets sur le système (clé de démarrage, icône, rafraîchissement) sont regroupés dans `PreferenceEffects` sous forme de `PreferenceBinding`. Chaque liaison applique son réglage au démarrage, ce qui corrige un état qui aurait divergé (exécutable déplacé, entrée supprimée), puis à chaque changement de sa valeur uniquement.
- **Démarrage avec Windows par la clé `Run` de l'utilisateur**, plutôt qu'une tâche planifiée ou un raccourci dans le dossier Démarrage : pas de droits administrateur, visible et désactivable depuis le Gestionnaire des tâches, deux appels FFI. Le détail est dans [installation.md](installation.md).
- **Icône de notification** : le réglage `trayIconEnabled` est relié à `TrayIcon.show()` / `hide()` (section 11).

## 11. Icône de notification

**Une icône par manette**, avec une batterie remplie selon le niveau et le pourcentage dessiné à côté. Sans manette, c'est l'icône de l'application, en version claire ou sombre selon la barre des tâches. L'infobulle donne le modèle, le niveau, l'état de charge, la précision et la connexion.

**Un hôte natif plutôt qu'un paquet.** `tray_manager` et `system_tray` ne gèrent qu'une seule icône. Surtout, les clics, le menu contextuel (`TrackPopupMenuEx`, une boucle modale) et l'interception de la fermeture doivent s'exécuter sur le thread de la fenêtre et répondre de façon synchrone, ce que Dart ne peut pas garantir. Le partage des rôles :

| Côté | Rôle |
|---|---|
| Dart (`NotificationAreaTrayIcon`) | Quelles icônes afficher (`TrayEntries`), les dessiner (`BatteryIconPainter`), tenir la surveillance |
| Canal `game_controller_monitor/notify_icons` | `style` (taille et thème attendus), `setIcons` (la liste complète), `setHideOnClose` ; en retour `styleChanged` |
| C++ (`windows/runner/notify_icon_host.cpp`) | `Shell_NotifyIconW`, clic (ouvrir la fenêtre), menu (Ouvrir, Quitter), fermeture vers la zone de notification, redémarrage d'Explorer (`TaskbarCreated`) |

**Des emplacements stables.** L'icône à la position *i* garde toujours l'identifiant *i + 1*. Windows mémorise par identifiant si l'utilisateur a choisi d'afficher l'icône sur la barre des tâches ou dans le menu masqué : ce choix reste valable quelle que soit la manette affichée.

**Dessin.** Les icônes sont dessinées en Dart (`dart:ui`) à la taille exacte de la zone de notification (16 px à 100 %, 24 px à 150 %), alignées sur les pixels, puis converties en `HICON` (DIB 32 bits avec alpha). Une icône réduite à partir d'une grande image rendrait les chiffres illisibles. Le texte prend toute la place disponible : « 100 » est donc écrit plus petit que « 88 ». La couleur suit les seuils de la jauge des cartes, et le contour et les chiffres suivent le thème de la barre des tâches, redessinés quand il change (`WM_SETTINGCHANGE`).

**Fermer range l'application.** Avec l'icône, la croix masque la fenêtre (sans bouton dans la barre des tâches) et l'application se quitte par le menu de l'icône. La surveillance continue alors, puisque les icônes affichent des niveaux à jour. Elle reste pilotée par les événements, comme décrit en section 3. Sans icône, la croix quitte l'application, comme avant.

**Une seule instance** (voir [installation.md](installation.md)). Sans cela, l'instance lancée à l'ouverture de session et celle ouverte depuis le menu Démarrer coexisteraient, chacune avec ses icônes.
