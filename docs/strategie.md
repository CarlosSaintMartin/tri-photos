# Stratégie — Tri Photos (projet perso, sans business)

## 1. Problème
- **Le problème** : trier la pellicule dans l'app Photos est lent (ouvrir, sélectionner, supprimer), donc on ne le fait jamais et elle déborde.
- **Pour qui** : Charles seul, qui a des temps morts de quelques minutes et une main libre, mais pas l'énergie de faire un « grand ménage ».

## 2. Alternatives
- **App Photos native** : fait tout (supprimer, favori, album, doublons récents), mais sans flux continu : chaque photo coûte plusieurs gestes, et rien ne pousse à continuer.
- **Apps de tri par swipe du grand public** : il en existe (hypothèse : plusieurs, souvent avec abonnement ou publicité ; je ne les nomme pas faute de vérification). À vérifier : prix, pub, ce qu'elles envoient comme données.
- **Ce que l'app perso fait mieux** (à confirmer à l'usage) :
  - tirage au hasard, qui rend la séance légère et sans effort de méthode ;
  - panier de suppression avec une seule confirmation iOS, donc moins de peur de se tromper ;
  - aucun compte, aucun serveur, aucune pub, et exactement les gestes voulus (haut = partager, bas = album) ;
  - gratuit, et modifiable à volonté.

## 3. Modèle économique
Aucun. Gratuit, usage perso, budget 0 €, pas d'échéance. Le seul « coût » est le temps de Charles (retours de compilation, réinstallation).

## 4. Périmètre du MVP
**But du MVP** : vérifier qu'on trie vraiment plus vite et plus souvent qu'avec Photos.

**Le cœur (à garder absolument, par priorité)**
1. Fil plein écran, photos et vidéos au hasard.
2. Swipe gauche (à supprimer) / droite (garder).
3. Panier de suppression, grille de vérification, une seule confirmation.
4. Mémoire des photos déjà gardées (sinon le fil se répète).
5. Annuler ↶.
6. Compteur d'espace libéré (c'est la récompense, peu coûteux).

**Pouvant sortir de la v1 (du plus facile à reporter au moins facile)**
| Fonction | Verdict |
|---|---|
| Filtres : mois, albums, panoramas, portraits, rafales, Live Photos | Reporter. Garder au plus « captures d'écran » et « vidéos », qui sont les plus gros gains |
| Filtre selfies, favoris | Reporter |
| Swipe bas = dernier album + bouton Album (création incluse) | Reporter en v1.1 |
| Swipe haut + pile « à partager » | Reporter ; garder au plus le bouton partager simple |
| Favori ♥ | Reporter ou garder (très petit) |
| Lecture muette des vidéos | Garder en simple (photo fixe d'abord si ça complique) |

Les points « Plus tard » du brief (recherche par mot, doublons/flou) restent hors v1.

## 5. Indicateurs de succès
Suivis à l'œil, sans outil de mesure :
- **Photos triées par séance** : objectif indicatif de 50 ou plus (hypothèse à ajuster).
- **Go libérés** au total (le compteur de l'app) et après 1 mois.
- **Fréquence** : au moins 3 séances par semaine pendant 4 semaines.
- **Confiance** : zéro suppression regrettée.
- **Test décisif** : Charles ouvre l'app spontanément plutôt que Photos.

## 6. Risques
| Risque | Gravité | Parade |
|---|---|---|
| Suppression accidentelle | Haute | Panier + grille + confirmation iOS ; « Supprimés récemment » garde 30 jours ; annuler ↶ |
| Lassitude (le tri reste une corvée) | Moyenne | Séances courtes, compteur, rien d'obligatoire |
| Réinstallation tous les 7 jours (compte gratuit) | Moyenne | Peut tuer l'usage. Prévoir un rappel ; savoir que la mémoire du « déjà trié » peut être perdue à la réinstallation (vérifier) |
| Erreurs de compilation sans retour direct (Claude ne compile pas) | Moyenne | Petites étapes, Charles renvoie les messages tels quels, v1 minimale |
| Tirage au hasard : un même gros tas qui paraît sans fin | Faible | Compteur du « reste à trier » |
| Photos iCloud non téléchargées (lentes, ou impossibles à lire hors ligne) | Moyenne | À tester tôt (hypothèse) |

## Je recommande
- Un MVP très serré : fil au hasard, gauche/droite, panier avec confirmation unique, mémoire des gardées, annuler, compteur.
- Tester 2 à 4 semaines avant d'ajouter partage, albums et filtres.
- Prévoir un jalon « ça compile et ça affiche une photo » avant toute fonction.

## Ça m'inquiète
- La réinstallation tous les 7 jours : c'est le plus gros risque d'abandon, bien plus que le code.
- Compiler sans pouvoir tester depuis le cloud : les allers-retours risquent d'user la motivation.
- La confiance dans la suppression : un seul faux pas et l'app est abandonnée.

## Questions ouvertes pour l'utilisateur
1. Les photos sont-elles toutes sur l'iPhone ou en partie dans iCloud (« optimiser le stockage ») ?
2. Combien de photos environ, et quelle part de captures d'écran et de vidéos ?
3. Es-tu d'accord de reporter albums, partage en pile et filtres après le premier test ?
4. Que se passe-t-il à la réinstallation : accepter de repartir de zéro, ou chercher une parade ?
5. As-tu déjà essayé une app de tri par swipe ? Qu'est-ce qui t'a gêné ou plu ?
