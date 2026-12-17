# Plan — Tri Photos (validé le : en attente)

## En 5 lignes
- Quoi : une app iPhone pour trier sa pellicule en swipant (gauche = à supprimer, droite = garder).
- Pour qui : Charles seul, petites séances à une main.
- Pourquoi : trier dans Photos est lent ; ici une photo = un geste, et une seule confirmation pour tout supprimer.
- Comment : app native SwiftUI + PhotoKit, aucun serveur, rien ne quitte l'iPhone sauf partage volontaire.
- Méthode : petite v1, 2 semaines d'usage, puis on ajoute.

## Périmètre v1
**Dedans** : fil au hasard (photos + vidéos), swipe gauche/droite, panier de suppression avec grille de vérification et une seule confirmation iOS, annuler ↶, compteur « ≈ X Go dans le panier », bouton partager (feuille iOS) sur la photo affichée, filtres un à la fois : captures, vidéos, mois.
**Après la porte des 2 semaines (v2)** : swipe haut = pile à partager, swipe bas + bouton = ajouter à un album, favori ♥, autres filtres (selfies, Live, rafales, portraits, panoramas, favoris, albums), réglages.
**Plus tard** : recherche par mot, doublons, photos floues.

## Écrans v1
1. **Accueil / autorisation** : explique en une phrase, demande l'accès Photos (gère « accès limité » et « refusé » avec un bouton vers Réglages).
2. **Tri** (écran principal) : photo plein écran fond noir ; pendant le geste, teinte + mot (« Supprimer » rouge / « Garder » vert) + vibration au seuil (35 % de la largeur) ; barre du bas : ↶, partager, panier (avec compteur) ; en haut : filtre actif.
3. **Panier** : grille des photos à supprimer, toucher une photo = la retirer du panier, bouton « Supprimer N photos (≈ X Go) » → confirmation iOS.
4. **Filtres** : feuille avec Toutes / Captures / Vidéos / Mois.

## Architecture (raison de chaque choix)
- **SwiftUI + PhotoKit, iOS 17 minimum** : seule façon de supprimer des photos ; natif = fluide. Expo et web écartés.
- **Projet généré par XcodeGen, la CI le fabrique** (`project.yml` → `TriPhotos.xcodeproj`, committé sur main par GitHub Actions) : Charles n'a rien à créer, il ouvre le .xcodeproj après un Pull. Le Team ID est inscrit dans `project.yml` (sinon la régénération efface l'équipe choisie dans Xcode). Projet écrit au format 56 (lisible dès Xcode 14).
- **Compilation automatique GitHub Actions** (Mac GitHub, simulateur, sans signature) à chaque push : l'IA lit les erreurs et corrige avant que Charles récupère le code. Nécessite le dépôt public (quota illimité). La « logique testable sur Linux » de l'architecte est abandonnée (pas de Swift ici, doublon de la CI).
- **Mémoire** : les photos gardées vont dans l'album « Triées » de Photos (survit à une réinstallation, visible dans Photos, pas caché) ; le panier dans un petit fichier JSON local ; le filtre dans UserDefaults.
- **Taille des photos** : clé non documentée `fileSize`, lue avec protection (si absente → pas de chiffre), affichée « ≈ ».
- **Récupération du code** : GitHub Desktop sur le Mac (bouton « Fetch / Pull »), puis ▶ dans Xcode.

## Données
- Photo (PhotoKit, identifiant local) — jamais copiée.
- Album « Triées » (PhotoKit) = photos gardées.
- `panier.json` = liste d'identifiants à supprimer.
- Réglages : filtre actif.

## Étapes de construction (chacune testable sur l'iPhone)
0. **Mise en route** : Charles installe GitHub Desktop, crée le projet Xcode « TriPhotos » dans le dossier du dépôt (guide pas à pas), pousse. L'IA ajoute la compilation automatique et un `.gitignore`. *Fini quand* : la compilation GitHub est verte et l'app vide s'ouvre sur l'iPhone.
1. **Une photo** : autorisation Photos + une photo au hasard plein écran, toucher = suivante. *Fini quand* : Charles voit ses photos défiler.
2. **Swipe + garder** : gauche/droite avec teinte, mot, vibration ; droite = album « Triées », qui ne reviennent plus ; gauche = simplement suivante pour l'instant ; annuler ↶. *Fini quand* : 20 swipes, l'album « Triées » existe dans Photos, ↶ marche.
3. **Panier** : gauche = panier (gardé si on ferme l'app), écran grille, retirer une photo, compteur. *Fini quand* : le panier survit à une fermeture de l'app.
4. **Suppression** : bouton « Supprimer N photos », une seule confirmation iOS. *Test obligatoire* : d'abord sur 3 photos sans valeur (captures), vérifier qu'elles sont dans « Supprimés récemment ». *Fini quand* : test réussi.
5. **Finitions v1** : compteur ≈ Go, bouton partager, filtres captures / vidéos / mois, vidéos (image + durée, toucher = lecture muette), cas d'erreur (photo iCloud pas encore téléchargée, accès refusé, pellicule vide / tout trié).
→ **Porte de décision** : 2 semaines d'usage, puis on choisit la v2.

## Désaccords tranchés
- Stratège (petite v1) vs UX (4 swipes) : petite v1 choisie par Charles ; les 4 directions viendront en v2, le design UX est gardé pour ce moment.
- Partage : le stratège le reportait ; un simple bouton partager est gardé en v1 (peu coûteux, demandé explicitement). La pile « à partager » attend la v2.
- Album caché « Triées » : impossible de cacher un album ; il sera visible dans Photos (accepté).
- Logique Swift testée sur Linux : abandonnée au profit de la compilation GitHub.

## Risques et parades
- **Suppression accidentelle** → panier + grille + confirmation iOS + 30 jours dans « Supprimés récemment » ; test sur 3 photos à l'étape 4.
- **Suppression propagée par iCloud** (si Photos iCloud est activé, supprimer ici supprime partout) → rappel affiché sur le bouton de suppression.
- **Garder par erreur** → ↶ annuler ; et retirer de l'album « Triées » dans Photos la fait revenir.
- **Expiration tous les 7 jours** (compte gratuit) → relancer ▶ depuis Xcode ; l'album « Triées » garde la mémoire quoi qu'il arrive.
- **Compilation OK mais comportement faux** → chaque étape testée par Charles sur l'iPhone avant la suivante.
- **Chiffres GitHub/Apple donnés de mémoire** → vérifiés à l'étape 0.
