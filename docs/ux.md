# UX — Tri Photos (nom provisoire)

## 1. Persona
**Charles**, francophone, pas développeur, iPhone récent (iOS 17+). Sa pellicule déborde (captures, doublons, vidéos).
- Il trie dans les temps morts (file d'attente, métro) : séances de 2 à 5 minutes, **une main, pouce seul**, parfois debout et secoué.
- Il veut aller vite, mais **a peur de supprimer une photo précieuse**. Il n'aime pas les menus, ni les mots techniques.
- Il ne lit pas les modes d'emploi : tout geste doit se comprendre en le faisant, et se défaire en un geste.

## 2. Parcours clés

### A. Premier lancement et autorisation Photos
1. Écran d'accueil : une phrase (« Trie ta pellicule en swipant »), un bouton « Commencer ».
2. Avant la fenêtre iOS, une ligne explique pourquoi : « Les photos restent sur ton iPhone. Rien n'est envoyé. »
3. Fenêtre iOS : **Accès complet** (recommandé), **Accès limité** ou **Refuser**.
4. Accès complet : mini-démo des 4 gestes (voir §4), puis la première photo.
5. Accès limité : bandeau fin « Seules 120 photos sont visibles. [Ajouter des photos] » (ouvre le sélecteur iOS). On trie quand même.
6. Refusé : écran dédié, bouton « Ouvrir les Réglages » (voir §6).

### B. Séance de tri
1. Ouverture directe sur une photo au hasard, plein écran, fond noir (jamais d'écran intermédiaire après le 1er lancement).
2. Charles swipe : gauche (panier), droite (garder), haut (pile à partager), bas (dernier album). La photo suivante apparaît tout de suite.
3. Un bandeau discret confirme chaque action pendant 3 s avec « Annuler ↶ ».
4. Il touche ♥ pour un favori, « Album » pour choisir un autre album, ↶ pour revenir en arrière.
5. Compteur en haut : « Panier 23 · 1,4 Go ». Un toucher ouvre le panier.
6. Il quitte l'app quand il veut : rien à « terminer ». Panier et pile sont conservés.

### C. Vider le panier
1. Toucher le compteur (ou « Vérifier le panier » proposé tous les 30 éléments).
2. Grille de vignettes, tout est coché ; toucher une vignette la **retire du panier** (elle reste dans le fil, non gardée). Un appui long l'agrandit.
3. Bouton rouge en bas : « Supprimer 23 éléments (1,4 Go) ».
4. **Une seule** confirmation iOS. Annuler = le panier reste intact.
5. Écran de fin : « 23 éléments dans *Supprimés récemment* (30 jours). Pour libérer l'espace tout de suite, vide ce dossier dans Photos. »

### D. Partager la pile
1. Le bouton « Partager » du bas (ou le compteur « Pile 5 ») ouvre la même grille que le panier, en mode « à partager ».
2. Charles décoche ce qu'il ne veut pas, touche « Partager 5 éléments » : feuille de partage iOS.
3. Après le partage, la pile se vide (proposition « Vider la pile ? » si le partage a été annulé). Partager la photo affichée seule : bouton ⤴ de la barre du bas.

### E. Filtrer
1. Toucher la pastille en haut (« Toute la pellicule ») ouvre une feuille de filtres.
2. Il coche des types (captures, selfies, vidéos, Live, rafales, portraits, panoramas), favoris, un album, un mois.
3. Le bouton affiche en direct « Voir 312 photos (84 déjà triées exclues) ». Le fil se recharge, la pastille reste visible : « Captures · 312 ».
4. « Tout effacer » revient à la pellicule entière.

## 3. Écrans (7 au total, dont 3 feuilles)
| Écran | Rôle | Éléments principaux |
|---|---|---|
| 1. Accueil / autorisation | Expliquer et demander l'accès, une seule fois | Phrase, bouton, états refusé/limité |
| 2. **Tri** (écran principal) | Swiper | Photo/vidéo plein écran, pastille filtre et compteur en haut, barre du bas : ↶ ♥ Album ⤴ |
| 3. Filtres (feuille) | Choisir quoi trier | Pastilles de types, favoris, album, mois, compteur, « Tout effacer » |
| 4. Grille panier / pile (même écran, 2 modes) | Vérifier avant d'agir | Grille cochable, total en Go, gros bouton d'action |
| 5. Choix d'album (feuille) | Choisir ou créer un album | Liste récente d'abord, « Nouvel album… » |
| 6. Fin de séance / résultat | Confirmer, expliquer les 30 jours | Résumé, bouton « Continuer à trier » |
| 7. Réglages (petite feuille) | Rare : revoir les gardées, aide, accès | « Revoir les photos gardées », « Revoir l'aide », « Gérer l'accès » |

Style : noir pur, textes blancs SF Pro, un seul accent de couleur à la fois, pas de barre de navigation, pas d'onglets.

## 4. Quatre directions, sans erreur
**Indices pendant le geste** (la photo suit le doigt, légère rotation) :
- Teinte progressive proportionnelle à la distance + icône et **mot** au centre (« Supprimer », « Garder », « À partager », « Album Vacances ») : rouge, vert, bleu, jaune. Jamais la couleur seule.
- Le mot de l'album affiche son nom : on sait où ça va avant de lâcher.
- Sous le seuil, le mot reste pâle ; au seuil, il devient plein et la photo « colle ».

**Seuils** : horizontal 35 % de la largeur ou vitesse > 600 pt/s ; vertical 25 % de la hauteur. Verrouillage d'axe après 12 pt (le geste est horizontal OU vertical, jamais diagonal ; en cas de doute, ça revient). Lâcher avant le seuil : retour en ressort, rien ne se passe.

**Vibrations** : léger « clic » en franchissant le seuil (on peut renoncer en revenant en arrière), vibration plus nette à la validation, vibration « avertissement » si le panier dépasse 100 éléments.

**Annuler** : ↶ en permanence dans la barre du bas, + bandeau 3 s après chaque action. Historique de 20 actions, y compris le favori et l'album. Rien n'est irréversible avant la confirmation iOS du panier, donc le swipe gauche est sans risque.

**Apprentissage** : à la 1re photo, la carte bouge d'elle-même dans les 4 directions avec ses mots (5 s, ignorable), puis, pour les 10 premiers swipes, un mot-guide s'affiche brièvement au bord. Rejouable dans Réglages.

**Conflits avec iOS**
- Swipe haut depuis le bas de l'écran = barre d'accueil / sélecteur d'apps. Swipe bas depuis le haut = Centre de notifications.
- Parade, cumulée :
  1. Un geste vertical ne compte que s'il **démarre à plus de 48 pt des bords haut et bas** (la photo reste plein écran, mais la zone active est réduite).
  2. `defersSystemGestures(on: .bottom)` : un 1er balayage depuis le bord ne quitte pas l'app, il faut le refaire (comportement déjà familier sur iOS).
  3. La barre du bas (boutons ≥ 44 pt) garde le pouce au-dessus de la zone système, et chaque swipe vertical a son bouton : ⤴ pour la pile, Album pour l'album.
  4. Réglage « Désactiver les swipes verticaux » si Charles se fait piéger ; les boutons suffisent alors.
- Pas de navigation avec retour par swipe depuis le bord gauche : tout passe par des feuilles.

## 5. User stories
**Indispensable**
- Je vois mes photos et vidéos au hasard, plein écran, sans réglage préalable.
- Je swipe à gauche, à droite, en haut, en bas, avec un retour visuel clair.
- Je vérifie le panier puis je supprime en une seule confirmation.
- J'annule le dernier geste.
- Les photos déjà gardées ne reviennent pas.
- Je comprends ce qui se passe si l'accès Photos est limité ou refusé.

**Important**
- Je partage la pile en une fois, ou la photo affichée seule.
- Je mets en favori, j'ajoute à un album (existant ou nouveau).
- Je vois l'espace dans le panier, avec un message honnête (« à libérer »).
- Je filtre par type, album, mois, favoris, avec le nombre de photos.
- Le panier et la pile survivent à la fermeture de l'app.
- VoiceOver : toutes les actions sont disponibles sans swipe.

**Plus tard**
- Annulation multiple, « revoir les gardées », statistiques de la séance.
- Son des vidéos au toucher, widget « 20 photos à trier », rappel doux.
- Recherche par mot, doublons, photos floues (déjà au brief).

## 6. États vides, erreurs, accessibilité
**États vides**
- Tout trié (dans ce filtre) : « Rien d'autre à trier ici. [Changer de filtre] [Revoir les gardées] ».
- Pellicule vide ou filtre sans résultat : message simple et bouton « Tout effacer ».
- Panier / pile vide : « Rien ici. Swipe à gauche pour ajouter ».

**Erreurs**
- **Accès refusé** : écran « Tri Photos a besoin d'accéder à tes photos » + bouton « Ouvrir les Réglages ». Au retour dans l'app, vérification automatique.
- **Accès limité** : la bannière reste tant que c'est limité ; les photos hors sélection n'existent pas pour l'app (le préciser).
- **Photo sur iCloud non téléchargée** : afficher la vignette basse définition avec un nuage ; on peut trier sans télécharger. Taille inconnue : compteur « ≈ ». Au partage, téléchargement avec progression, message clair si hors ligne (« Pas de connexion : la photo reste dans la pile »).
- **Vidéo longue** : lecture muette seulement si < 2 min, sinon image fixe + durée + ▶ ; chargement limité à quelques secondes, jamais de téléchargement complet pour trier. Les grosses vidéos sont les plus utiles à supprimer : afficher leur taille.
- **Échec de suppression** (la photothèque a changé) : message, les éléments restants restent dans le panier.
- **Photo disparue** entre-temps : elle est retirée en silence.

**Accessibilité**
- VoiceOver : chaque photo est décrite (type, date, durée) et propose des **actions personnalisées** : Supprimer (panier), Garder, Ajouter à la pile, Ajouter à l'album X, Favori, Annuler. Annonce vocale après chaque action. Les 4 swipes ne sont jamais la seule voie.
- Texte compatible Dynamic Type ; contraste AA sur le noir ; icônes + mots, pas la couleur seule.
- « Réduire les animations » : fondu au lieu du vol de la carte. Cibles tactiles ≥ 44 pt.

---
## Je recommande
- 4 swipes **et** une barre de boutons permanente (↶, ♥, Album, ⤴) : filet de sécurité contre les conflits iOS, VoiceOver et la découvrabilité.
- Zone active verticale réduite + `defersSystemGestures` + axe verrouillé.
- Panier et pile persistants, une seule grille de vérification réutilisée, une seule confirmation iOS.
- Compteur nommé « dans le panier » plutôt que « libéré » tant que Supprimés récemment n'est pas vidé.

## Ça m'inquiète
- Swipe haut / bas vers les bords : même avec la parade, risque de sortie involontaire de l'app ; à tester sur le vrai iPhone.
- « Espace libéré » trompeur : iOS garde 30 jours les éléments supprimés, l'espace n'est rendu qu'après vidage.
- Réinstallation tous les 7 jours (compte gratuit) : si l'app est supprimée au lieu d'être réinstallée par-dessus, la liste des « gardées » est perdue et les photos reviennent.
- Accès limité : l'app peut sembler « vide » ou incohérente si Charles ne comprend pas la sélection.
- Tout est tiré au hasard : les doublons proches n'apparaissent pas ensemble, ce qui rend la comparaison impossible.

## Questions ouvertes pour l'utilisateur
1. Le swipe bas doit-il ouvrir le choix d'album la 1re fois (aucun « dernier album » connu) ? Je propose oui.
2. Les photos « gardées » doivent-elles pouvoir revenir (bouton « Revoir les gardées ») ? Et le panier s'efface-t-il quand on retire une photo, ou la remet-on dans le fil ?
3. Vidéos : muettes seulement, ou un toucher pour activer le son ?
4. Rafales et Live Photos : traiter le lot comme une seule photo ? Je propose oui.
5. Veux-tu mémoriser les gardées dans un album Photos caché « Triées » (survit à la réinstallation, mais ajoute un album) ?
6. Veux-tu pouvoir désactiver les swipes verticaux si ils te dérangent ?
