import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:twitter_login/twitter_login.dart';
// Note: AuthService should be UI-agnostic; UI handles navigation and dialogs.

class AuthService {
  static final _auth = FirebaseAuth.instance;

  // =========================
  // SIGN-UP EMAIL/PASSWORD
  // =========================
  static Future<String> signUp(
      String name, String email, String password) async {
    if (Firebase.apps.isEmpty) {
      return 'Firebase non initialisé. Veuillez configurer Firebase (ex: `flutterfire configure` ou ajouter la configuration appropriée pour la plateforme).';
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user?.updateDisplayName(name);
      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Error";
    } catch (e) {
      return e.toString();
    }
  }

  // =========================
  // SIGN-IN EMAIL/PASSWORD
  // =========================
  static Future<String> signIn(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      return 'Firebase non initialisé. Veuillez configurer Firebase (ex: `flutterfire configure` ou ajouter la configuration appropriée pour la plateforme).';
    }
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Error";
    }
  }

  // =========================
  // GOOGLE SIGN-IN
  // =========================
  static Future<String> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      return 'Firebase non initialisé. Veuillez configurer Firebase pour utiliser Google Sign-In.';
    }
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final userCred = await FirebaseAuth.instance.signInWithPopup(provider);
        if (userCred.user != null) {
          return "success";
        }
        return 'Google sign-in cancelled or no user returned';
      }
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return 'Google sign-in cancelled'; // utilisateur annulé
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  // =========================
  // FACEBOOK SIGN-IN
  // =========================
  static Future<String> signInWithFacebook() async {
    if (Firebase.apps.isEmpty) {
      return 'Firebase non initialisé. Veuillez configurer Firebase pour utiliser Facebook Sign-In.';
    }
    try {
      if (kIsWeb) {
        final provider = FacebookAuthProvider();
        final userCred = await FirebaseAuth.instance.signInWithPopup(provider);
        if (userCred.user != null) {
          return "success";
        }
        return 'Facebook sign-in cancelled or no user returned';
      }
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final OAuthCredential facebookCredential =
            FacebookAuthProvider.credential(result.accessToken!.token);
        await _auth.signInWithCredential(facebookCredential);
        return "success";
      } else if (result.status == LoginStatus.cancelled) {
        return 'Facebook login cancelled';
      } else {
        return result.message ?? "Facebook login failed";
      }
    } catch (e) {
      return e.toString();
    }
  }

  // =========================
  // TWITTER / X SIGN-IN
  // =========================
  static Future<String> signInWithTwitter() async {
    if (Firebase.apps.isEmpty) {
      return 'Firebase non initialisé. Veuillez configurer Firebase pour utiliser Twitter/X Sign-In.';
    }
    try {
      if (kIsWeb) {
        final provider = TwitterAuthProvider();
        final userCred = await FirebaseAuth.instance.signInWithPopup(provider);
        if (userCred.user != null) {
          return "success";
        }
        return 'Twitter sign-in cancelled or no user returned';
      }
      final twitterLogin = TwitterLogin(
        apiKey: 'YOUR_TWITTER_API_KEY',
        apiSecretKey: 'YOUR_TWITTER_API_SECRET',
        redirectURI: 'YOUR_TWITTER_REDIRECT_URI',
      );

      final authResult = await twitterLogin.login();

      if (authResult.status == TwitterLoginStatus.loggedIn) {
        final twitterAuthCredential = TwitterAuthProvider.credential(
          accessToken: authResult.authToken!,
          secret: authResult.authTokenSecret!,
        );
        await _auth.signInWithCredential(twitterAuthCredential);
        return "success";
      } else if (authResult.status == TwitterLoginStatus.cancelledByUser) {
        return 'Twitter login cancelled';
      } else {
        return authResult.errorMessage ?? "Twitter login failed";
      }
    } catch (e) {
      return e.toString();
    }
  }

  // =========================
  // UTILS
  // =========================
  // Note: UI should handle showing errors and navigation based on return value.
}
