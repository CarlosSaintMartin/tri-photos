# Brief — Tri Photos (nom provisoire)

## En une phrase
Une app iPhone perso pour trier sa pellicule en swipant : gauche = supprimer, droite = garder, haut = partager.

## Problème et contexte
La pellicule déborde (captures, doublons, vidéos inutiles). Trier dans l'app Photos est lent : il faut ouvrir, sélectionner, supprimer. Projet perso de Charles, distinct de Curio / Brain Feed.

## Utilisateurs
Charles seul, sur son iPhone. Usage : petites séances dans les temps morts, une main.

## Fonctionnalités v1 (indispensables)
- Fil de photos et vidéos plein écran, tirées **au hasard** dans la pellicule (vidéos en lecture muette).
- Swipe **gauche = à supprimer**, **droite = garder**, **haut = à partager**.
- **Panier de suppression** : les swipes à gauche s'accumulent ; en fin de séance, grille de vérification puis une seule confirmation iOS. Les photos vont dans « Supprimés récemment » (30 jours).
- **Partage** : bouton partager (feuille de partage iOS) sur la photo affichée + pile « à partager » envoyée en une fois.
- **Annuler ↶** le dernier swipe.
- **Favori ♥** (met la photo en favori dans Photos).
- **Ajouter à un album** : bouton « Album » (choisir un album existant ou en créer un) ; swipe **bas** = ajouter au dernier album utilisé.
- **Compteur d'espace libéré** (Mo/Go) pendant la séance.
- **Filtres** : captures d'écran, selfies, vidéos, Live Photos, rafales, portraits, panoramas, favoris, albums, mois.
- Les photos déjà triées (« gardées ») ne reviennent pas.

## Plus tard
- Recherche par mot (« plage », « chien ») par analyse d'image faite sur l'iPhone.
- Détection de doublons / photos floues.

## Hors périmètre
Pas de compte, pas de serveur, pas de cloud, pas de publication App Store. Aucune photo ne quitte l'iPhone (sauf partage volontaire).

## Plateformes et design
iPhone uniquement, app native Swift/SwiftUI. Sobre façon Apple : photo plein écran sur fond noir, teinte rouge/verte discrète pendant le swipe, vibrations légères.

## Données, intégrations, contraintes légales
Accès à la photothèque (PhotoKit). Mémoire locale minimale : liste des photos déjà triées. Pas de sauvegarde nécessaire (si l'app est réinstallée, on repart de zéro : acceptable).

## Contraintes techniques
- Charles n'est pas développeur ; il a un Mac avec Xcode.
- Code écrit par Claude dans le cloud, poussé sur un nouveau dépôt GitHub privé ; Charles récupère et lance ▶ dans Xcode. Claude ne peut pas compiler l'app iOS depuis le cloud : les erreurs de compilation reviennent par Charles.
- Compte Apple **gratuit** : l'app doit être réinstallée depuis Xcode tous les 7 jours.

## Business
Gratuit, usage perso. Budget 0 €. Pas d'échéance.

## Façon de travailler
Explications simples, sans jargon. Construction pilotée par /orchestrateur.

## Hypothèses à valider
- Swipe haut = « à partager » (pile), en plus du bouton partager.
- Swipe bas = ajouter au dernier album utilisé (le bouton Album sert à en choisir un autre).
- « Gardée » = ne revient plus dans le fil au hasard (mémorisé sur l'iPhone).
- Version d'iOS récente (17 ou plus) sur l'iPhone de Charles.
- Nom de l'app à choisir (provisoire : « Tri Photos »).
