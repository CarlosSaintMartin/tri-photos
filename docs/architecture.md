# Architecture — Tri Photos

## 1. Stack
- **SwiftUI + PhotoKit (+ un peu d'UIKit/AVKit)**, Swift 5.10/6, **iOS 17 minimum**.
- Pourquoi iOS 17 : `@Observable` (état simple sans `ObservableObject`), `.sensoryFeedback` (vibrations), `ContentUnavailableView`,
  `scrollTargetBehavior`, APIs PhotoKit stables depuis des années. Pas besoin d'iOS 18/26 : moins de risques d'API mal devinée.
- Écartés : UIKit pur (plus verbeux, plus de code = plus d'erreurs de compilation) ; React Native / Flutter (couche de plus,
  modules PhotoKit tiers incomplets pour suppression/albums) ; PWA (aucun accès en écriture à la pellicule) ; SwiftData (inutile, voir §3).

## 2. Créer le projet Xcode sans Xcode côté IA
| Option | Pour | Contre |
|---|---|---|
| A. `.xcodeproj` écrit à la main | zéro geste pour Charles | fichier `project.pbxproj` fragile : une faute = projet qui ne s'ouvre pas, impossible à diagnostiquer pour lui |
| B. XcodeGen (`project.yml`) | fichier lisible | Charles doit installer Homebrew + XcodeGen et relancer une commande à chaque nouveau fichier |
| **C. Charles crée le projet vide une fois dans Xcode** | projet valide garanti ; depuis Xcode 16 le dossier de l'app est « synchronisé » : tout fichier `.swift` ajouté sur disque est compilé automatiquement, sans toucher au projet | 10 min de gestes guidés au départ |

**Recommandé : C.** Procédure unique (à écrire pas à pas pour Charles dans `docs/installation.md`) :
1. Installer **GitHub Desktop**, cloner le dépôt privé (bouton « Fetch/Pull » ensuite, jamais de ZIP : un ZIP écraserait ses réglages).
2. Xcode › New Project › iOS › App ; nom `TriPhotos` ; Interface SwiftUI ; Storage **None** ; pas de tests ; enregistrer **dans** le dossier cloné.
3. Target › Signing & Capabilities : Team = « Charles … (Personal Team) » ; Bundle Identifier unique, ex. `fr.charles.triphotos.k7q2`.
4. Target › General : Minimum Deployments iOS 17.0 ; iPhone seulement ; orientation Portrait.
5. Target › Info : ajouter les clés ci-dessous. Puis Commit + Push dans GitHub Desktop. L'IA ne retouche ensuite que des `.swift`.
- Clés Info.plist (via l'onglet Info, **pas** de fichier `Info.plist` posé dans le dossier synchronisé : erreur « Multiple commands produce ») :
  - `NSPhotoLibraryUsageDescription` = « Pour afficher et trier vos photos. » (obligatoire, sinon plantage à la demande d'accès).
  - `PHPhotoLibraryPreventAutomaticLimitedAccessAlert` = YES (évite l'alerte iOS à chaque lancement en accès limité).
  - Pas besoin de `NSPhotoLibraryAddUsageDescription` (couvert par l'accès lecture-écriture).
- iPhone : activer **Mode développeur** (Réglages › Confidentialité et sécurité), câble la 1re fois, puis faire confiance au certificat
  (Réglages › Général › VPN et gestion de l'appareil).

## 3. Modèle de données local
| Donnée | Type | Où |
|---|---|---|
| Photos gardées | `Set<String>` (`localIdentifier`) | fichier JSON `Application Support/memoire.json` |
| Panier de suppression | `[String]` ordonné | même JSON (survit à une fermeture d'app en pleine séance) |
| Pile à partager | `[String]` | même JSON |
| Dernier album | `String?` (id de la collection) | `UserDefaults` |
| Filtre choisi | petit `Codable` | `UserDefaults` |
| Pile d'annulation, compteur de séance | en mémoire seulement | — |
- JSON plutôt qu'UserDefaults pour les gardées : 20 000 ids ≈ 1 Mo, UserDefaults n'est pas fait pour ça. Écriture atomique
  (`.atomic`), regroupée (au plus 1 fois/s et à la mise en arrière-plan). SwiftData écarté : macros non testables sur Linux, migrations.
- Les ids de photos supprimées entre-temps sont ignorés au chargement (nettoyage paresseux).

## 4. Points PhotoKit délicats
- **Accès** : `PHPhotoLibrary.requestAuthorization(for: .readWrite)`. Cas `.limited` : l'app ne voit que la sélection ; afficher
  un écran « Donner accès à toutes les photos » (lien Réglages) + bouton `presentLimitedLibraryPicker`. `PHPickerViewController` écarté
  (lecture seule, ne permet ni suppression ni favori). Cas `.denied` : écran d'explication.
- **Tirage au hasard** : `PHAsset.fetchAssets(...)` renvoie un `PHFetchResult` paresseux (`count` et `object(at:)` sont rapides même à
  50 000 photos). Au début de séance : permutation `Array(0..<count).shuffled()` (50 000 Int ≈ 400 Ko), on avance dedans en sautant les
  gardées / panier / pile. Jamais d'énumération complète des assets. Après une suppression ou un changement de pellicule
  (`PHPhotoLibraryChangeObserver`), refaire le fetch et la permutation (les indices bougent).
- **Filtres** : type → smart albums (`.smartAlbumScreenshots`, `SelfPortraits`, `Videos`, `LivePhotos`, `Bursts`, `DepthEffect` = portraits,
  `Panoramas`, `Favorites`) puis `fetchAssets(in:options:)` ; mois → `predicate "creationDate >= %@ AND creationDate < %@"` ; albums perso →
  `fetchAssetCollections(with: .album, subtype: .albumRegular)`. Selfies n'existent qu'en smart album (pas de `mediaSubtype`).
  Rafales : par défaut seule la photo représentative est renvoyée, c'est voulu. v1 : un filtre de type + un mois optionnel (pas de combinaisons).
- **Images** : `PHCachingImageManager`, taille cible = écran × échelle, `.aspectFit`, `deliveryMode .opportunistic` (une image floue puis
  la nette : le rappel est appelé **deux fois** → ne pas l'envelopper dans `withCheckedContinuation`, sinon plantage « resumed twice »).
  `startCachingImages` sur les 4 suivantes, `stopCaching` sur les passées. Annuler les requêtes des cartes quittées (`cancelImageRequest`).
- **iCloud** : `isNetworkAccessAllowed = true` + `progressHandler` ; tant que l'original n'est pas là, afficher la vignette floue et un
  petit indicateur ; le swipe reste toujours possible (ne jamais bloquer).
- **Vidéos** : `requestPlayerItem(forVideo:)` (réseau autorisé), `AVQueuePlayer` + `AVPlayerLooper`, `isMuted = true`, session audio
  `.ambient` (ne coupe pas la musique). Affichage par un petit `UIViewRepresentable` avec `AVPlayerLayer` (le `VideoPlayer` SwiftUI
  ajoute des commandes et capte les gestes). Un seul lecteur actif à la fois.
- **Suppression** : `performChanges { PHAssetChangeRequest.deleteAssets(assets as NSArray) }` sur tout le panier → **une** alerte système
  « Supprimer N éléments ? ». Si Charles annule, l'appel renvoie une erreur : garder le panier intact. Les photos vont dans « Supprimés récemment ».
- **Favori** : `PHAssetChangeRequest(for:).isFavorite.toggle()` dans `performChanges` ; normalement sans alerte (à confirmer au 1er essai).
- **Album** : ajout `PHAssetCollectionChangeRequest(for: album)?.addAssets(...)` ; création `creationRequestForAssetCollection(withTitle:)`
  puis `placeholderForCreatedAssetCollection.localIdentifier` pour le retenir comme « dernier album ». Ne proposer que les albums où
  `canPerform(.addContent)` est vrai (pas les smart albums ni albums partagés).
- **Taille pour le compteur** : `PHAssetResource.assetResources(for:)` puis `value(forKey: "fileSize")`. **Clé non documentée** : marche
  depuis iOS 10 et largement utilisée, mais Apple peut la retirer → encapsuler (renvoie `nil` si absente) et afficher « ≈ ».
  C'est **approximatif** de toute façon : (1) l'espace n'est réellement libéré qu'après vidage de « Supprimés récemment » (30 j) ;
  (2) avec « Optimiser le stockage », l'iPhone n'a qu'une version réduite : le chiffre reflète surtout l'espace **iCloud** libéré.
  Libellé proposé : « ≈ 1,2 Go à libérer ». Live Photo = photo + vidéo associée (additionner les ressources).
- **Partage** : préparer des fichiers temporaires (`PHAssetResourceManager.writeData(for:toFile:)`, réseau autorisé, avec progression),
  puis `UIActivityViewController(activityItems: [URL])` via `UIViewControllerRepresentable` : gère N éléments, photos et vidéos mélangées.
  `ShareLink` écarté pour la pile (il faut des `Transferable` déjà prêts, pas de progression). Vider le dossier temporaire après.
- **Gestes** : `DragGesture` sur 4 directions avec seuil + direction dominante. Attention : bord haut = Centre de notifications, bord bas =
  barre d'accueil ; les swipes doivent partir du milieu de l'écran (zone morte de ~40 pt en haut et en bas).

## 5. Structure des fichiers (petits fichiers, < 150 lignes chacun)
```
TriPhotos/                     ← dépôt
  Package.swift                ← pour tester le Noyau sur Linux (non utilisé par Xcode)
  Tests/NoyauTests/            ← tests Swift pur (hors dossier de l'app)
  TriPhotos.xcodeproj          ← créé par Charles, jamais modifié par l'IA
  TriPhotos/                   ← dossier synchronisé, tout y est compilé
    TriPhotosApp.swift
    Noyau/        Tirage.swift  Seance.swift (annulation, panier, pile, compteur)  Memoire.swift (Codable + JSON)  Taille.swift (format Mo/Go)  Filtre.swift
    Photos/       Bibliotheque.swift (accès, fetch, filtres)  ChargeurImages.swift  ActionsPhotos.swift (suppr., favori, album)  TailleAsset.swift  ExportPartage.swift
    Ecrans/       FilView.swift  CarteMedia.swift  LecteurVideo.swift  GesteSwipe.swift  BarreBoutons.swift
                  PanierView.swift  PileView.swift  ChoixAlbumView.swift  FiltresView.swift  AccesView.swift  FeuillePartage.swift
    Assets.xcassets
```
- Règle : `Noyau/` n'importe que `Foundation` (aucun PhotoKit/SwiftUI). Les types PhotoKit restent dans `Photos/`.

## 6. Tester sans Mac côté IA
- **Linux** : installer la chaîne Swift officielle (swiftly) sur le serveur. `Package.swift` déclare une cible `Noyau` avec
  `path: "TriPhotos/Noyau"` et des tests `@testable import Noyau` → `swift build && swift test`. Couvre : tirage sans répétition,
  exclusion des gardées, annulation (y compris annuler un favori/album), panier/pile, compteur, (dé)codage JSON, format des tailles, filtres.
- **Le vrai filet : GitHub Actions sur macOS.** Un workflow lance `xcodebuild build -scheme TriPhotos -destination 'generic/platform=iOS Simulator'
  CODE_SIGNING_ALLOWED=NO` à chaque push ; l'IA lit le résultat avec `gh run view --log-failed` et corrige **avant** que Charles ne
  récupère quoi que ce soit. Gratuit : dépôt privé ≈ 2 000 min/mois mais macOS compte ×10 → ≈ 200 min, soit ~40 compilations ;
  illimité si le dépôt est public (aucune photo dedans, mais le code serait visible). Supprime presque tous les allers-retours humains.
- Risques de non-compilation : APIs SwiftUI/PhotoKit invisibles sous Linux ; **réglages de concurrence** — Xcode 26 crée des projets
  avec isolation `MainActor` par défaut et Swift 6 « Approachable Concurrency » : le `Package.swift` doit reproduire les mêmes réglages
  (lire `project.pbxproj` après création) ; signatures d'API devinées. Parades : APIs iOS 17 classiques, fichiers courts, CI macOS.

## 7. Coûts et limites
- 0 € : Xcode, compte Apple gratuit, GitHub (privé), GitHub Desktop, Actions dans le quota.
- Compte gratuit : l'app **expire après 7 jours** (elle refuse de s'ouvrir) → rebrancher et ▶ dans Xcode ; les données (gardées) sont
  conservées tant qu'on ne supprime pas l'app et qu'on garde le même bundle id. Max **3 apps** perso installées par iPhone, 10 identifiants
  d'app créés par 7 jours (ne pas changer de bundle id à tout va). Pas de TestFlight, pas d'App Store.
- Mac + Xcode ≥ 16 requis (dossiers synchronisés) ; Xcode doit savoir compiler pour la version d'iOS de l'iPhone.

## Je recommande
- SwiftUI + PhotoKit, iOS 17 ; projet créé une fois par Charles dans Xcode (option C), GitHub Desktop pour récupérer le code.
- CI GitHub Actions macOS dès le premier jour : l'IA corrige ses erreurs de compilation seule.
- Noyau en Swift pur testé sur Linux ; mémoire = un fichier JSON + UserDefaults.
- Compteur affiché « ≈ … à libérer », assumé approximatif.

## Ça m'inquiète
- Clé `fileSize` non documentée (compteur) ; espace réellement libéré seulement après 30 j.
- Écart de réglages de concurrence Swift entre Xcode 26 et le build Linux.
- Gestes 4 directions vs gestes système iOS (haut/bas) ; vidéos iCloud lentes à charger.
- Expiration tous les 7 jours : vite pénible pour un usage « temps morts ».

## Questions ouvertes pour Charles
1. Version de macOS et d'Xcode sur le Mac ? Version d'iOS de l'iPhone ? Taille approximative de la pellicule, iCloud Photos activé ?
2. Dépôt privé (≈ 40 compilations auto/mois) ou public (illimité, code visible) ?
3. Une photo retirée du panier à la vérification : « gardée » ou remise dans le tirage ? Une photo partagée : considérée comme gardée ?
4. Filtres : un seul à la fois suffit-il en v1 ?
5. Nom définitif de l'app (le bundle id, lui, ne devra plus changer) ?
