# Flutter Firebase Authentication App

Une application Flutter complète avec authentification Firebase, permettant l'inscription, la connexion et les connexions sociales via Google, Facebook et X (Twitter).

## 📋 Fonctionnalités

- **Inscription par email/mot de passe** : Créer un nouveau compte avec Firebase Authentication
- **Connexion par email/mot de passe** : Se connecter avec un compte existant
- **Connexion sociale** :
  - Google Sign-In (web et natif)
  - Facebook Login (web et natif)
  - X/Twitter Sign-In (web et natif)
- **Gestion de l'état** : Provider pour gérer l'état d'authentification
- **Gestion des erreurs robuste** : Messages d'erreur clairs et contrôle du loader

## 🏗️ Architecture

### Pages principales

- **`lib/screens/signup_page.dart`** : Page d'inscription avec formulaire et boutons de connexion sociale
- **`lib/screens/signin_page.dart`** : Page de connexion avec formulaire et boutons de connexion sociale
- **`lib/screens/home_page.dart`** : Page d'accueil (protégée) affichant le message de bienvenue

### Services

- **`lib/services/auth_service.dart`** : Service centralisé pour :
  - `signUp(name, email, password)` : Inscription
  - `signIn(email, password)` : Connexion email/password
  - `signInWithGoogle()` : Connexion Google (web popup ou natif SDK)
  - `signInWithFacebook()` : Connexion Facebook (web popup ou natif SDK)
  - `signInWithTwitter()` : Connexion X/Twitter (web popup ou natif SDK)

### Configuration

- **`lib/main.dart`** : Point d'entrée, initialisation Firebase avec `DefaultFirebaseOptions`
- **`lib/firebase_options.dart`** : Configuration Firebase générée par `flutterfire configure`

## 🚀 Mise en place

### Prérequis

- Flutter SDK 3.16.0 ou supérieur
- Un compte Firebase
- Les outils : Git, FlutterFire CLI

### 1. Cloner le projet

```bash
git clone <repo_url>
cd tp
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Configurer Firebase

Utilisez la CLI FlutterFire pour configurer votre projet Firebase :

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

**Étapes :**
1. Sélectionnez votre projet Firebase (ou créez-en un)
2. Validez les plateformes à configurer (web, Android, iOS, macOS, Windows, Linux)
3. La commande génère automatiquement `lib/firebase_options.dart`

### 4. Configurer les fournisseurs OAuth (Google, Facebook, X)

#### Pour **Google Sign-In** :
1. Allez à [Google Cloud Console](https://console.cloud.google.com)
2. Créez des identifiants OAuth 2.0 :
   - **Pour Web** : Ajouter `http://localhost:8080` et votre domaine de production en "URI de redirection autorisés"
   - **Pour Android** : Générer la clé SHA-1 via `./gradlew signingReport`
   - **Pour iOS** : Ajouter le `Bundle ID` de votre app
3. Téléchargez le fichier `google-services.json` (Android) ou `GoogleService-Info.plist` (iOS)

#### Pour **Facebook Login** :
1. Allez à [Facebook Developers](https://developers.facebook.com)
2. Créez une app et ajouter le SDK Facebook
3. Configurez les URI de redirection :
   - **Pour Web** : `http://localhost:8080/` et votre domaine de production
   - **Pour Android** : Hash de clé SHA-1
   - **Pour iOS** : Bundle ID

#### Pour **X/Twitter Sign-In** :
1. Allez à [Twitter Developer Portal](https://developer.twitter.com)
2. Créez une nouvelle app avec les droits "Read and Write"
3. Configurez les **Callback URLs** :
   - **Pour Web** : `http://localhost:8080/auth/twitter/callback`
   - **Pour Production** : Votre URL de production
4. Remplacez les placeholders dans `lib/services/auth_service.dart` :
   ```dart
   apiKey: 'YOUR_TWITTER_API_KEY',
   apiSecretKey: 'YOUR_TWITTER_API_SECRET',
   redirectURI: 'YOUR_TWITTER_REDIRECT_URI',
   ```

## 🧪 Mode Test : Web-Server

L'application est testée en utilisant le mode **web-server** de Flutter, idéal pour les environnements Codespaces.

### ⚡ Démarrage rapide en 5 étapes

#### **Étape 1 : Vérifier que le web est activé**

```bash
flutter config --enable-web
```

#### **Étape 2 : Installer les dépendances**

```bash
flutter pub get
```

#### **Étape 3 : Lancer le serveur web**

```bash
flutter run -d web-server
```

**Sortie attendue :**
```
Launching lib/main.dart on web-server in debug mode...
Waiting for connection from debug service on web-server...
✓ Built build/web
✓ Built web server

🔥  To hot reload changes while running, press "r". To hot restart (and rebuild state), press "R".
For a more detailed help message, type "h". For a quit the app, press "q".

Debug service listening on ws://127.0.0.1:xxxxx
The Dart DevTools debugger and profiler is available at: http://127.0.0.1:xxxxx
```

#### **Étape 4 : Accéder à l'application**

Ouvrez votre navigateur à :
- **Localement** : `http://localhost:8080`
- **Dans Codespaces** : L'onglet "Ports" affichera l'URL publique

#### **Étape 5 : Tester les flux d'authentification**

L'application devrait charger et afficher la page de **Connexion (Sign In)**.

---

### 📝 Procédure détaillée de test

#### 1️⃣ **Tester l'inscription (Sign Up)**

1. Cliquez sur le lien **"Sign Up"** (en bas de la page de connexion)
2. Remplissez le formulaire d'inscription :
   - **Full name** : Votre nom complet
   - **Email** : Une adresse email valide
   - **Password** : Un mot de passe (minimum 6 caractères)
3. Cliquez sur le bouton **"Sign Up"**

**Résultats attendus :**
- ✅ **Succès** : Redirection vers la page d'accueil (Home)
- ❌ **Erreur "Email already in use"** : L'email existe déjà dans Firebase
- ❌ **Erreur "Password should be at least 6 characters"** : Le mot de passe est trop court

#### 2️⃣ **Tester la connexion (Sign In)**

1. Retournez à la page de **Connexion**
2. Entrez l'email et le mot de passe que vous avez créés
3. Cliquez sur **"Sign In"**

**Résultats attendus :**
- ✅ **Succès** : Redirection vers la page d'accueil (Home)
- ❌ **Erreur "user-not-found"** : L'email n'existe pas
- ❌ **Erreur "wrong-password"** : Le mot de passe est incorrect

#### 3️⃣ **Tester la connexion sociale (Google, Facebook, X)**

**Pour Google :**
1. Sur la page d'inscription ou de connexion, cliquez sur le bouton **G** (Google)
2. Une fenêtre popup s'ouvre
3. Connectez-vous avec votre compte Google
4. Autorisez l'accès à l'application
5. ✅ Redirection vers la page d'accueil

**Pour Facebook :**
1. Cliquez sur le bouton **f** (Facebook)
2. Une fenêtre popup s'ouvre
3. Connectez-vous avec votre compte Facebook
4. Autorisez l'accès à l'application
5. ✅ Redirection vers la page d'accueil

**Pour X/Twitter :**
1. Cliquez sur le bouton **X** (Twitter)
2. Une fenêtre popup s'ouvre
3. Connectez-vous avec votre compte X
4. Autorisez l'accès à l'application
5. ✅ Redirection vers la page d'accueil

#### 4️⃣ **Tester la page d'accueil (Home)**

Une fois connecté, vous devriez voir :
- Texte : **"Welcome, [Name]!"** (où [Name] est votre nom ou prénom)
- Bouton de **déconnexion** (icône en haut à droite)

Cliquez sur l'icône de déconnexion pour revenir à la page de connexion.

### 🛑 Arrêter le serveur

Appuyez sur **`Ctrl+C`** dans le terminal.

### 🌐 Accéder à l'application dans GitHub Codespaces

1. **Dans VS Code Codespaces**, cliquez sur l'onglet **"Ports"** (bas de l'écran)
2. Vous verrez le port **8080** listé avec le statut "Forwarded"
3. Cliquez sur l'URL générée (ex: `https://...github.dev`) pour ouvrir l'app dans votre navigateur
4. Ou faites un **clic droit** → **"Open in Browser"**

---

## 📝 Alternatives de test

### Script de serveur Web statique (pour la production)

Après compiler pour web :

```bash
flutter build web --release
./scripts/serve_build_web.sh
```

Ceci construit la version optimisée et la sert sur `http://localhost:8080`.

### Sur appareil physique (Android/iOS)

```bash
# Android
flutter run -d android

# iOS (macOS requis)
flutter run -d ios
```

## 🔧 Dépannage

### "Firebase non configuré" lors de l'authentification

**Solution :**
1. Vérifiez que `flutterfire configure` s'est exécuté avec succès
2. Assurez-vous que `lib/firebase_options.dart` existe
3. Vérifiez que votre projet Firebase est correctement configuré dans la console Firebase

### Erreur de redirection OAuth

**Problème :** "Invalid redirect URI"

**Solution :**
1. Vérifiez que votre URI de redirection correspond exactement dans :
   - Console Firebase
   - Console du fournisseur (Google, Facebook, Twitter)
   - URL d'exécution (`http://localhost:8080` pour le développement)

### Problème de dépendances

```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Analyser le code

```bash
flutter analyze
```

### Exécuter les tests

```bash
flutter test
```

## 📚 Structure des fichiers

```
lib/
├── main.dart                      # Point d'entrée, initialisation Firebase
├── firebase_options.dart          # Configuration Firebase (généré)
├── screens/
│   ├── signin_page.dart           # Page de connexion
│   ├── signup_page.dart           # Page d'inscription
│   └── home_page.dart             # Page d'accueil
├── services/
│   └── auth_service.dart          # Service d'authentification
└── shims/
    └── promise_js_shim.dart       # Shim temporaire (peut être supprimé)

test/
└── widget_test.dart               # Tests de widgets

scripts/
├── serve_web.sh                   # Lance le serveur web
└── serve_build_web.sh             # Construit et sert la version production
```

## 🎯 Points clés du code

### AuthService

- **Toutes les méthodes retournent un `String`** : `"success"` ou un message d'erreur
- **Pas de BuildContext** : L'UI gère la navigation et les dialogs
- **Vérifications Firebase** : `Firebase.apps.isEmpty` pour s'assurer que Firebase est initialisé

### Pages d'authentification

- **Mounted checks** : Vérifier `if (!mounted) return;` après chaque `await` pour éviter les avertissements Flutter
- **Capture de contexte** : `final ctx = context;` au début des closures async
- **Try/catch/finally** : Gérer les exceptions et s'assurer que le loader s'arrête

### Spécificités Web vs Natif

```dart
if (kIsWeb) {
  // Utiliser signInWithPopup pour web
  final userCred = await FirebaseAuth.instance.signInWithPopup(provider);
} else {
  // Utiliser les SDK natifs pour Android/iOS
  // GoogleSignIn, FacebookAuth, TwitterLogin
}
```

## 📖 Ressources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter for Web](https://flutter.dev/docs/get-started/web)
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Flutter Facebook Auth](https://pub.dev/packages/flutter_facebook_auth)
- [Twitter Login for Flutter](https://pub.dev/packages/twitter_login)
- [Provider State Management](https://pub.dev/packages/provider)

## 📝 Notes importantes

- **Clés sensibles** : Les clés Twitter doivent être stockées de manière sécurisée (variables d'environnement, secrets GitHub, etc.)
- **CORS** : Pour web, assurez-vous que les domaines sont correctement configurés dans Firebase
- **Tests** : Avant la production, testez sur web, Android, et iOS
- **Prochaines étapes** : Implémenter la persistance de session, stocker les profils dans Firestore, ajouter les rôles d'utilisateurs

---

**Développé avec Flutter 3.16+ et Firebase Auth**
