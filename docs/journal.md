# Journal

## 17 déc. 2026 — Construction de la v1
- Projet généré par XcodeGen (`project.yml`, iOS 17, iPhone, Swift 5) ; le `TriPhotos.xcodeproj` et `Config/Info.plist` sont régénérés et committés par la compilation GitHub (`.github/workflows/build.yml`).
- Code Swift dans `TriPhotos/` : autorisation, fil au hasard avec swipe, album « Triées », annuler, panier persistant (JSON), suppression en un appel, taille ≈ Go, partage, filtres (toutes, captures, vidéos, mois), vidéos en lecture muette, états d'erreur.
- Guide d'installation : `docs/installer.md`. Reste à valider sur iPhone : tout le comportement réel (voir protocole de test).
