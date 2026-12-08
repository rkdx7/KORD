# Repository Guidelines

## Objectif du projet

Développer KORD, un addon PvP de coordination pour la dernière version de WoW Forever. Client fourni : **1.60.1 (71309)**. Les addons installés déclarent l’interface `16001` ; vérifier les API en jeu avant l’implémentation. Voir `docs/MAPS.md` pour les cartes et leurs sources. BG ciblés : Goulet des Chanteguerres, Bassin d’Arathi, Vallée d’Alterac et Îles des Sombrelances.

## Fonctionnalités attendues

- Ajouter des points interactifs et des boutons à la carte existante de chaque BG.
- Saisir un nombre d’ennemis par boutons et afficher ce signalement manuel sur la carte.
- Proposer un bouton « Clean » qui remet le compteur à zéro et prévient le groupe.
- Permettre à tous de demander un nombre précis de renforts ou de défenseurs à un emplacement.
- Proposer un objectif prioritaire `Target`, unique par carte, remplacé par le dernier signalement accepté et expirant après 120 secondes. Défense et objectif respectent mute et anti-spam.
- Prévoir plusieurs catégories de notifications, notamment présence ennemie, zone nettoyée et renforts demandés.
- Préfixer les annonces avec `[KORD]` par défaut. L’option `Hide [KORD] prefix` retire le préfixe des messages et alertes. Le salut d’avant-match `Hello team!` est toujours sans préfixe. Conserver le préfixe technique du protocole pour la synchronisation.

Définir l’expiration, la synchronisation et la gestion des signalements contradictoires avant développement. Ne pas présenter les compteurs comme une détection automatique.

## Langue de l’addon

L’addon entier doit être en anglais, quelle que soit la langue du client : boutons, menus, paramètres, infobulles, erreurs, notifications et annonces. Utiliser les noms anglais des zones et objectifs. Centraliser les textes et la correspondance entre identifiants de zones et noms anglais ; vérifier les noms propres à WoW Forever dans le client cible plutôt que d’inventer des traductions. Exemples : `[KORD] Blacksmith: need 3 players` et `[KORD] Farm: clear`.

L’option `Short PvP callouts` est désactivée par défaut. Les variantes courtes conservent les noms anglais des objectifs, les comptages, la faction et le caractère estimé des délais. Elles suivent indépendamment le réglage du préfixe.

## Interface et adoption

Privilégier des boutons lisibles et une carte peu encombrée. Envoyer des annonces compréhensibles dans le chat du BG pour les joueurs sans addon. Prévoir des notifications configurables ; leurs modalités restent à préciser. Fournir une installation simple et une documentation illustrée.

## Paramètres et joueurs masqués

Ajouter un menu `Settings` avec une section `Muted Players`. Permettre d’ajouter un joueur, de consulter la liste et de rétablir ses alertes avec `Unmute`. Conserver cette liste entre les sessions. Identifier les émetteurs de manière fiable, en tenant compte du royaume si le client le permet.

Le mute est local à l’utilisateur : ignorer les signalements KORD du joueur masqué avant toute mise à jour de carte, notification visuelle ou sonore. Il ne modifie pas les alertes reçues par les autres utilisateurs et ne constitue pas un blocage général du chat du jeu. Appliquer ce filtre à toutes les catégories, y compris Clean et demandes de renforts.

## Protection anti-spam

Règle proposée : dix annonces maximum par joueur sur une fenêtre glissante de vingt secondes, toutes actions confondues, y compris « Clean ». Une action diffusée via chat et synchronisation compte une seule fois. Refuser les annonces excédentaires, afficher le délai restant et ne pas les mettre en attente. Filtrer aussi les signalements entrants excessifs par émetteur ; l’addon ne contrôle pas les messages saisis directement dans le chat.

## Identité et distribution

Le nom retenu par le propriétaire est **KORD**. Utiliser cette graphie dans l’interface, la documentation et les messages. Préparer une description et un logo cohérents ; la disponibilité du nom reste à vérifier avant publication.

Utiliser le dépôt public [rkdx7/KORD](https://github.com/rkdx7/KORD), créé par le propriétaire. Viser une publication sur CurseForge après vérification de la compatibilité et des conditions de distribution.

## Structure et développement

Le dossier installable `KORD/` contient `Data.lua`, `Model.lua`, `Capture.lua`, `Status.lua`, `UI.lua`, `Orders.lua`, `HUD.lua`, `Core.lua` et le manifeste `.toc`. `tests/` contient les tests Lua ; `docs/` les recherches et validations en jeu. Utiliser quatre espaces en Lua. Exécuter `python3 scripts/run_tests.py` pour les tests et `python3 scripts/package.py` pour le ZIP. Aucun formatter ou linter supplémentaire n’est configuré.

La version 1.0.24 couvre les quatre BG. Alterac comprend huit tours et bunkers, sept cimetières, deux mines et quatre boss et capitaines. Les Îles des Sombrelances comprennent quatre bases et le drapeau central. Les positions fournies par le client passent avant les positions de référence, et les placements personnalisés restent prioritaires. Expiration des signalements ennemis : 30 secondes, configurable à 60 ou 120. Les demandes de renforts et de défense expirent après 60 secondes depuis la dernière demande acceptée de même catégorie sur la même base, sans annonce Clean. Le dernier signalement reçu remplace le précédent par catégorie ; ne pas additionner les compteurs. Le mode simulation ne doit jamais envoyer de message réseau.

## Validation et contributions

Tester chaque BG : compteurs, Clean, renforts, synchronisation, expiration et notifications. Vérifier que toute l’interface et les annonces restent en anglais sur un client français. Tester ajout au mute, persistance, filtrage de toutes les alertes et réactivation, sans affecter les autres joueurs. Vérifier les limites anti-spam, notamment la onzième annonce et la libération du quota après vingt secondes. Consigner les validations en jeu.

Utiliser des commits courts et ciblés ; aucune convention historique n’est vérifiable. Chaque pull request décrit son objectif, ses tests et illustre les changements d’interface.

Les délais de capture sont distincts des annonces manuelles : états fournis par le client, estimation signalée par `~`, aucune prise de contrôle déduite du seul passage du temps. Afficher sur la carte et sous la mini-carte ; validation réelle du client requise.

Le HUD indépendant de la carte affiche les chronos de capture au-dessus des icônes des objectifs, en rouge pour la Horde et en bleu pour l’Alliance. La liste sous les icônes regroupe les signalements actifs par objectif et affiche leur durée restante. Sauvegarder la position et l’état réduit du panneau. Les compteurs continuent lorsque le panneau est réduit.

Afficher le HUD en BG ou pendant la simulation explicitement activée ; le masquer hors BG à la fin de la simulation. Respecter le réglage persistant `Battlefield panel: ON/OFF`, y compris en simulation. Les paramètres restent accessibles via la mini-carte.

Chaque BG dispose d’un réglage `KORD: ON/OFF`, activé par défaut. OFF désactive les panneaux, les marqueurs, la simulation et les échanges de ce BG et restaure les icônes Blizzard. Garder les paramètres accessibles et conserver les préférences individuelles du BG.

Les réponses de volontaires sont uniques par joueur et liées au jeton de la demande courante. Seul l’auteur annule sa demande ; une mise à jour réinitialise les réponses. Les emblèmes de faction reflètent exclusivement les données du client : pleine couleur pour contrôlé, moitié couleur pour capture. Éditer les positions ne change jamais les identifiants réseau.

Les consignes privées passent par `Orders.lua` : sélection explicite du destinataire, de la base et de l’action, aperçu puis clic Send whisper. Revalider l’identité du joueur avant envoi ; partager le quota global et ne jamais envoyer en simulation. Les informations jointes doivent être fraîches, les captures estimées indiquées. Préserver le clic droit natif et proposer `/kord orders` en secours.

Intégrer la grille Bases dans le contenu du HUD, au-dessus des demandes ; elle suit sa position, sa réduction et son réglage de visibilité. Ne pas recréer de panneau Bases séparé sous la mini-carte.

## Version de l’addon

Incrémenter la version corrective à chaque modification de l’addon, sauf si une autre version est explicitement demandée. Utiliser le même numéro dans `KORD/Data.lua` et `KORD/KORD.toc`, puis mettre à jour le changelog. Vérifier que le numéro apparaît en bas à gauche de Settings dans la copie installée.

## Feature commits

Create one commit per independently revertible feature. Include its related interface, protocol and validation changes together. Keep unrelated work out of that commit.
