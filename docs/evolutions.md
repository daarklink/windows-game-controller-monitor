# Points à faire évoluer

## Zone de notification

L'icône par manette est en place (voir choix techniques, section 11). Pistes :

- **Visibilité sous Windows 11** : une nouvelle icône arrive dans le menu masqué (flèche ˄) tant que l'utilisateur ne l'a pas épinglée (Paramètres > Personnalisation > Barre des tâches > Autres icônes de la barre d'état système). Aucune API publique ne permet de l'épingler. Chaque emplacement garde le même identifiant, le choix n'est donc à faire qu'une fois par emplacement. Un message au premier lancement pourrait l'expliquer.
- **Menu par manette** : le menu contextuel est le même pour toutes les icônes ; il pourrait afficher le détail de la manette (modèle, connexion, précision de la mesure).
- **Alerte de batterie faible** : une notification Windows (`NIF_INFO`) sous un seuil, portée par l'icône déjà présente.
- **Localisation** : les libellés du menu sont en dur dans `windows/runner/notify_icon_host.cpp` ; les passer depuis Dart avec le reste des textes une fois l'application traduite.

## Version Linux

Implémenter `ControllerPlatform` dans `lib/core/linux` puis l'ajouter à `app/platform_selection.dart` :

- lecture : `/sys/class/power_supply/*` (les pilotes `hid-playstation`, `hid-nintendo` et `xpadneo` y publient `capacity` et `status`), rattachés aux manettes via `/sys/class/input` ;
- notifications : un moniteur udev (`libudev` en FFI) sur les sous-systèmes `input` et `power_supply`, dont les événements `change` couvrent aussi la batterie, donc sans repli périodique.

Le reste (`core`, `presentation`, `widgets`) ne change pas.

## Batterie des manettes non Xbox

WGI ne renvoie généralement pas de rapport de batterie pour la DualShock 4, la DualSense ou la Switch Pro : la carte affiche « Niveau de batterie non communiqué ». Pistes :

- lire les rapports HID d'entrée (`CreateFile` + `ReadFile` sur le chemin HID) : la batterie y est codée dans un octet connu pour chaque modèle ;
- un `ControllerConnectionSource` composite qui enrichit les connexions WGI avec ces lectures HID.

## Lien USB ⇄ Bluetooth plus fiable

- **Persister les liens** : remplacer `InMemoryControllerLinkStore` par une version fichier (JSON dans `%APPDATA%\GameControllerMonitor`, à côté des préférences, sur le modèle de `JsonFilePreferencesStore`), à condition de confirmer sur le matériel que `NonRoamableId` est stable d'une session à l'autre.
- **Lien déterministe** : le service GATT *Device Information* (`0x180A`) des manettes Xbox en Bluetooth LE expose peut-être le numéro de série, que l'USB fournit aussi (`USB\VID_045E&PID_0B12\<numéro de série>`). À vérifier, puis lire via `Windows.Devices.Bluetooth.GenericAttributeProfile`.
- **Période de grâce** : lors d'une bascule, la carte disparaît puis réapparaît (même identifiant) une à deux secondes plus tard. Retarder la publication d'une déconnexion de quelques secondes éviterait ce clignotement.

## Niveau exact en USB pendant la recharge

En USB, le protocole GIP ne transmet que quatre paliers (voir choix techniques, section 4) : pendant une recharge, l'application affiche un niveau approximatif. Pistes :

- estimer la progression à partir de la dernière mesure Bluetooth, du temps écoulé et d'une vitesse de charge typique du kit Play & Charge, en bornant le résultat par le palier GIP ;
- vérifier si GameInput, l'API qui succède à WGI, expose un niveau plus fin sur les versions récentes de Windows.

Le rapprochement « dernière mesure Bluetooth » se fait par modèle : avec plusieurs manettes identiques appairées, il faudrait le lien déterministe décrit plus haut.

## Fonctionnalités

- Alerte de batterie faible (notification Windows) en dessous d'un seuil configurable, naturellement portée par un nouvel observateur.
- Historique et estimation de l'autonomie restante (le `BatteryReport` fournit aussi `ChargeRateInMilliwatts`).
- Paramètres supplémentaires : intervalle du repli USB, seuil d'alerte, thème clair/sombre forcé. Il suffit d'ajouter une clé avec une valeur par défaut, voir [preferences.md](preferences.md).
- Localisation (`flutter_localizations` + ARB) : les textes de l'interface sont aujourd'hui en français en dur.

## Qualité

- Valider sur le matériel chaque transport (USB, Bluetooth, adaptateur Xbox Wireless) et compléter `known_products.dart` avec les identifiants rencontrés.
- Les objets WGI sont relus à chaque rafraîchissement ; s'ils deviennent nombreux, mettre en cache les `RawGameController` par `NonRoamableId`.
- Signature de code, éventuellement paquet MSIX : voir [installation.md](installation.md).
