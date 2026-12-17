# Journal

## 17 déc. 2026 — Construction de la v1
- Projet généré par XcodeGen (`project.yml`, iOS 17, iPhone, Swift 5) ; le `TriPhotos.xcodeproj` et `Config/Info.plist` sont régénérés et committés par la compilation GitHub (`.github/workflows/build.yml`).
- Code Swift dans `TriPhotos/` : autorisation, fil au hasard avec swipe, album « Triées », annuler, panier persistant (JSON), suppression en un appel, taille ≈ Go, partage, filtres (toutes, captures, vidéos, mois), vidéos en lecture muette, états d'erreur.
- Guide d'installation : `docs/installer.md`. Reste à valider sur iPhone : tout le comportement réel (voir protocole de test).

## 17 déc. 2026 — Corrections après relecture
- Swipe lié à la photo affichée (plus de décision sur une autre photo pendant l'animation), boutons bloqués pendant l'animation, geste annulé par iOS géré (GestureState).
- Suppression : on re-vérifie ce qui existe encore avant de supprimer et de vider le panier. Reconstruction du fil après la fin des ajouts à « Triées ». Mois limités à ceux qui ont des photos (240 max). Fichiers de partage temporaires effacés.
- Team ID : emplacement prévu dans `project.yml` ; procédure dans `docs/installer.md`. `docs/plan.md` mis à jour (projet généré par XcodeGen).
