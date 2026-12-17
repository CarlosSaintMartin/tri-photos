# Critique — Tri Photos

Lecture des 4 rapports. Les chiffres GitHub/Apple sont donnés de mémoire : à revérifier avant de s'y fier.
**Verdict** : les rapports s'accordent sur le fond (PhotoKit, panier, CI macOS), mais le plan construit toute la v1 du brief alors que la stratégie demande un MVP à tester 2 à 4 semaines. Personne n'a tranché : je tranche ici.

## 1. Contradictions
1. **Périmètre** (élevée). Stratégie : reporter swipes haut/bas, albums, partage en pile, filtres. Brief : tout est « indispensable ». UX : 4 swipes, 7 écrans, 2 grilles. Architecture : ~25 fichiers pour tout. → Adopter le MVP de la stratège comme v1 et corriger le brief en conséquence ; le reste en v1.1 après 2 semaines d'usage.
2. **Statut d'une photo après une action** (moyenne). Seul « droite = gardée » est défini. Haut, bas, favori, partage, retrait du panier : questions ouvertes dans l'UX (Q2) et l'architecture (Q3). → Règle unique : swipée à droite = traitée (ne revient plus) ; retirée du panier = redevient tirable ; supprimée = disparue.
3. **Filtres** (moyenne). Brief/UX : cumul types + favoris + album + mois avec compteur en direct (« Voir 312 photos, 84 exclues »). Architecture : un seul filtre de type + un mois, et aucun calcul « moins les gardées » prévu. → v1 : Tout / Captures / Vidéos, un seul à la fois.
4. **Rafales** (moyenne). UX : le lot compte pour une photo. Architecture : seule la photo représentative est renvoyée. Supprimer la représentative ne supprimerait donc probablement qu'une image, et la rafale reviendrait dans le fil (à tester). → v1 : traiter rafales et Live comme des photos simples, noter la limite.
5. **Libellé du compteur** (faible). Brief « espace libéré », UX « dans le panier », architecture « ≈ à libérer ». → « ≈ X Go dans le panier » partout.
6. **Mémoire après réinstallation** (moyenne). Brief : repartir de zéro est acceptable. UX Q5 : album caché « Triées ». Architecture : les données survivent si on réinstalle par-dessus. À ma connaissance PhotoKit ne sait pas cacher un album ordinaire. → Abandonner l'idée de l'album ; consigne écrite : « toujours ▶ par-dessus, ne jamais supprimer l'icône ».
7. **Accès limité** (faible). UX : on trie avec un bandeau. Architecture : écran « Donner accès à toutes ». → Bandeau + bouton, sans blocage.
8. **Zone morte des swipes verticaux** (faible). 48 pt (UX) contre 40 pt (architecture) : sans objet si les swipes verticaux sortent de la v1.

## 2. Sur-ingénierie en v1
| Élément | Gravité | Proposition |
|---|---|---|
| 4 directions + zone morte + `defersSystemGestures` + réglage « désactiver les verticaux » | élevée | 2 directions seulement : le conflit avec iOS disparaît. Les verticaux arrivent en v1.1, après test réel |
| Pile à partager (fichiers temporaires, UIActivityViewController, grille en 2 modes) | moyenne | Reporter. v1.1 : un bouton ⤴ sur la photo affichée |
| Historique d'annulation de 20 actions incluant favori/album | moyenne | Chaque annulation = une écriture PhotoKit inverse. v1 : ↶ ne défait que le dernier swipe gauche/droite |
| Chaîne Swift sur Linux + `Package.swift` + parité des réglages de concurrence | moyenne | Doublon de la CI macOS. Lancer `swift test` sur le runner macOS, supprimer la partie Linux |
| Lecture vidéo (AVQueuePlayer, Looper, UIViewRepresentable) | moyenne | v1 : image fixe + durée + taille, ce qui suffit pour décider. Lecture muette en v1.1 |
| Démo animée, mots-guides sur 10 swipes, écran Réglages, actions VoiceOver, Dynamic Type | faible | Une phrase au 1er lancement. Garder seulement le contraste et « icône + mot » (gratuits) |
| Filtres : 8 types, albums, mois | faible | Voir §1.3 |
| Seuil à la vitesse, rotation, vibrations à 3 niveaux | faible | Décalage simple + une vibration à la validation |

## 3. Hypothèses fragiles
1. **« Ça compile » n'est pas « ça marche »** (élevée). La CI prouve la compilation, pas la suppression, l'accès limité, iCloud ou les gestes : le simulateur a peu de photos, aucune iCloud. → Pour chaque étape, 3 lignes de test pour Charles ; la 1re suppression se fait sur 3 captures sans valeur.
2. **Expiration tous les 7 jours** (élevée). Les 3 rapports la citent comme 1er risque d'abandon, aucun n'a de parade. → Dans Xcode, « Connect via network » (réinstallation sans câble) + rappel hebdomadaire dans l'agenda. Si Charles oublie 2 fois : étudier AltStore (renouvelle via le Mac) ; le compte payant (99 €/an) est hors budget.
3. **Quota GitHub Actions** (moyenne). Dépôt privé ≈ 2 000 min/mois ; macOS ×10 ≈ 200 min ; un build à froid dure 4 à 8 min, soit 25 à 50 builds. Une semaine de mise au point peut les épuiser, au pire moment. → Dépôt **public** (aucune photo ni secret ; bundle id sans nom propre), sinon `workflow_dispatch` manuel + `cancel-in-progress` + plusieurs étapes par push. Vérifier aussi que l'image du runner a le même Xcode que celui de Charles.
4. **Clé `fileSize`** (moyenne). Pire que décrit : `value(forKey:)` sur une clé absente lève une exception Objective-C que Swift ne sait pas attraper, donc un plantage, pas un `nil`. → Protéger par `responds(to:)`, ne l'appeler qu'à l'ouverture du panier (pas à chaque swipe), étape isolée ; sinon afficher « 23 éléments » sans Go.
5. **Mémoire des gardées** (moyenne). Survit à ▶ par-dessus avec le même bundle id. Perdue si l'app est supprimée ; après restauration ou changement d'iPhone, les `localIdentifier` ne sont pas garantis identiques (à vérifier). Effet : des photos triées reviennent, gênant mais pas grave. → Pas de mécanisme en v1 ; en v1.1, export manuel du JSON via la feuille de partage.
6. **Swift 6 / Xcode 26** (moyenne). Erreurs de concurrence (callbacks PhotoKit hors thread principal, observer) très probables dans du code écrit à l'aveugle. → Après création du projet, Charles règle « Swift Language Mode = 5 » ; l'IA lit `project.pbxproj` et le `Package.swift` reprend les mêmes réglages.
7. **Matériel de Charles inconnu** (moyenne). Version de macOS, Xcode (≥ 16 requis), iOS de l'iPhone, iCloud « optimiser le stockage » : toutes les questions sont encore ouvertes. Une mise à jour d'iOS plus récente que son Xcode empêche de réinstaller. → Les poser avant d'écrire la moindre ligne.
8. **Photos iCloud** (moyenne). Affichage lent ou impossible hors ligne, tailles fausses. → Tester dès l'étape 2, sur une vraie pellicule.

## 4. Risques non mentionnés
- **Suppression propagée par iCloud** (élevée) : une photo supprimée disparaît aussi de l'iPad/du Mac et de la photothèque partagée (rattrapable 30 jours). → Le dire dans le message de confirmation du panier.
- **Droite accidentelle = exclusion définitive** (moyenne) : aucun moyen de revoir les gardées avant « plus tard ». → ↶ plus un bouton « Remettre les gardées dans le tirage » (une ligne de code).
- **Mise en place pour un non-développeur** (moyenne) : GitHub Desktop + Xcode + dossier synchronisé ; sans `.gitignore` (`xcuserdata`, `DerivedData`) les conflits `pbxproj` arrivent vite. → L'IA pose le `.gitignore` AVANT que Charles crée le projet ; « ne rien modifier dans Xcode ensuite ».
- **Accès de l'IA au dépôt** (moyenne) : il faut qu'elle puisse pousser et lire les runs (`gh run view`) sur un dépôt neuf. → Le vérifier à l'étape 0, pas à l'étape 6.
- **Chaleur, batterie, mémoire** (faible) : précharger des vidéos 4K. → Précharger 2 éléments, pas de lecture automatique en v1.
- **Charles seul juge de l'échec** (faible) : « test décisif » sans mesure. → Noter la date de chaque séance dans l'app (compteur local, 3 lignes).

## 5. Version simple (≈ 80 % de l'objectif)
**Contenu** : fil au hasard, gauche/droite, panier + une seule suppression, mémoire des gardées, ↶, compteur, filtre Tout/Captures/Vidéos. 4 écrans (accès, tri, panier, filtre en simple menu), ~10 fichiers. Hors v1 : verticaux, album, partage, favori, lecture vidéo, réglages.

**Étapes** (chacune compile en CI, puis Charles teste en moins de 10 minutes sur l'iPhone) :
0. **Préparation** : questions §3.7, dépôt, `.gitignore`, CI macOS, projet créé par Charles. Test : CI verte et « Hello » sur l'iPhone. Si ça échoue, tout le reste est inutile.
1. **L'app s'ouvre et affiche une photo** : demande d'accès, une photo fixe plein écran ; états refusé et limité. Test : elle apparaît ; refuser affiche le message.
2. **Photo au hasard + toucher = suivante** : permutation, préchargement. Test : 20 photos sans répétition, fluide, avec une photo iCloud.
3. **Swipe gauche/droite** : teinte + mot, retour en ressort, sans action réelle. Test : une main, debout, sans geste manqué.
4. **Gardées + panier** (JSON), compteur en nombre. Test : fermer/rouvrir sans répétition ; réinstaller par-dessus conserve la mémoire.
5. **Grille du panier + suppression unique**. Test : 3 captures sacrifiées d'abord ; annuler la confirmation iOS laisse le panier intact ; vérifier « Supprimés récemment ».
6. **↶ simple** (dernier swipe) + bouton « Remettre les gardées ». Test : annuler 3 fois de suite.
7. **Filtre Tout/Captures/Vidéos**, taille et durée affichées pour les vidéos. Test : le filtre change le fil.
8. **Taille ≈ Go** dans le panier, protégée (§3.4). Test : le chiffre est du bon ordre de grandeur, ou il est masqué.

**Porte de décision après l'étape 5** : 2 semaines d'usage avec rappel d'agenda hebdomadaire. Si l'app est ouverte spontanément, passer en v1.1 dans cet ordre : partager la photo, favori, album, swipe haut/bas, lecture vidéo. Sinon, corriger la friction (expiration, vitesse) avant d'ajouter quoi que ce soit.
