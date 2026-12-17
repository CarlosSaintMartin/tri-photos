# Installer Tri Photos sur ton iPhone (depuis un Mac)

À faire une seule fois, environ 30 minutes. Il te faut : un Mac avec Xcode, ton iPhone, son câble, ton identifiant Apple.

## 1. Vérifier ta version de Xcode
Ouvre Xcode, puis menu **Xcode > À propos de Xcode** : le numéro de version est affiché (il faut Xcode 15 ou plus). Si Xcode n'est pas installé, installe-le gratuitement depuis l'App Store (gros téléchargement).
Version de l'iPhone : Réglages > Général > Informations > Version iOS (il faut iOS 17 ou plus).

## 2. Récupérer le code
1. Installe **GitHub Desktop** (desktop.github.com), ouvre-le et connecte ton compte GitHub.
2. Menu **File > Clone repository**, onglet « URL », colle : `https://github.com/CarlosSaintMartin/tri-photos`, puis Clone.
3. Dans GitHub Desktop, bouton **Show in Finder** : un dossier `tri-photos` s'ouvre.
4. Double-clique sur **TriPhotos.xcodeproj** : Xcode s'ouvre.

## 3. Brancher ton compte Apple
1. Dans Xcode, clique sur **TriPhotos** (icône bleue, en haut à gauche), puis la cible **TriPhotos**, onglet **Signing & Capabilities**.
2. **Team** : choisis ton compte Apple (« Personal Team »). Si la liste est vide : Xcode > Réglages > Accounts > « + » > Apple ID.
3. Si Xcode dit que l'identifiant `com.charlesperso.triphotos` n'est pas disponible, ajoute un suffixe, par exemple `com.charlesperso.triphotos.charles`.

## 4. Préparer l'iPhone
1. Branche l'iPhone au Mac, déverrouille-le, touche « Faire confiance » si demandé.
2. Sur l'iPhone : Réglages > Confidentialité et sécurité > **Mode développeur** > active, redémarre l'iPhone, confirme.

## 5. Lancer l'app
1. En haut de Xcode, choisis ton iPhone dans la liste des appareils.
2. Clique sur **▶**. La première fois, c'est long.
3. Si l'app refuse de s'ouvrir (« développeur non approuvé ») : sur l'iPhone, Réglages > Général > **VPN et gestion de l'appareil** > ton compte > Faire confiance. Puis relance ▶.
4. Au premier lancement, autorise l'accès aux photos (« Autoriser l'accès à toutes les photos »).

### Me donner ton Team ID (une seule fois)
Après avoir choisi ton équipe, lis son identifiant : dans Xcode, cible **TriPhotos > Build Settings**, tape « Development Team » dans la recherche : la valeur de 10 caractères (lettres et chiffres, par ex. `AB12CD34EF`) est ton Team ID. Envoie-le-moi : je l'inscris dans le projet, et tu n'auras plus à rechoisir l'équipe après chaque mise à jour.
En attendant : si GitHub Desktop signale `project.pbxproj` modifié au moment de récupérer une mise à jour, clique **Discard changes** (clic droit sur le fichier), fais Pull, puis re-choisis l'équipe dans Signing & Capabilities.

## Mettre à jour (quand je corrige ou ajoute quelque chose)
1. GitHub Desktop : bouton **Fetch origin**, puis **Pull origin**.
2. Xcode : **▶**.

## Relancer tous les 7 jours
Avec un compte gratuit, l'app cesse de s'ouvrir après 7 jours. Rebranche l'iPhone et clique ▶ dans Xcode. Tu ne perds rien : les photos gardées sont dans l'album « Triées » de Photos ; le panier est conservé si l'app n'est pas supprimée (si tu la supprimes, le panier est perdu, mais tu peux simplement retrier : les photos déjà gardées ne reviennent pas).

## Premier test, avant de te servir de l'app
La suppression est la seule action risquée. Teste-la d'abord sur du sans valeur :
1. Dans l'app, filtre **Captures d'écran**.
2. Glisse **3 captures sans importance** vers la gauche (« Supprimer »), ouvre le panier (corbeille en bas à droite), vérifie les 3 vignettes.
3. Touche « Supprimer 3 photos » : iOS demande une confirmation. Accepte.
4. Ouvre Photos > Albums > **Supprimés récemment** : les 3 captures doivent y être (récupérables 30 jours).
5. Teste aussi : glisse une photo vers la droite, vérifie qu'elle apparaît dans l'album **Triées**, puis essaie le bouton ↶.
Si quelque chose est étrange, dis-le-moi avant d'aller plus loin.
