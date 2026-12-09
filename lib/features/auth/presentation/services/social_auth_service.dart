import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:developer';

class SocialAuthService {
  SocialAuthService();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String webClientId =
      "497495101884-r91thuo3s78lv42e4tftgtkt2talu34q.apps.googleusercontent.com";

  Future<Map<String, String>?> signInWithGoogle() async {
    try {
      print("🚀 Starting Google Sign-In");

      // Sign out any existing Google session first so user can choose account
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}

      // Initialize
      await GoogleSignIn.instance.initialize(serverClientId: webClientId);
      print("✅ GoogleSignIn initialized");

      // Sign in
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      print("👤 Google User: ${googleUser.email}");

      // Auth tokens
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null || googleAuth.idToken!.isEmpty) {
        print("❌ Google Sign-In Error: idToken is null or empty");
        return null;
      }

      print("🔑 Google ID Token: ${googleAuth.idToken}");

      // Firebase credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      print("🔥 Signing in with Firebase...");

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        print("❌ Google Sign-In Error: Firebase user is null");
        return null;
      }

      print("✅ Firebase login success");
      print("👤 UID: ${user.uid}");
      print("📧 Email: ${user.email}");

      // Firebase ID token (THIS is for backend)
      final idToken = await user.getIdToken(true) ?? '';

      log("🚀 FIREBASE ID TOKEN: \n$idToken", name: 'SocialAuthService');

      return {
        'provider': 'google',
        'idToken': idToken,
        'uid': user.uid,
        'email': user.email ?? '',
        'fullname': user.displayName ?? '',
        'profileImage': user.photoURL ?? '',
      };
    } catch (e) {
      print("❌ Google Sign-In Error / Cancelled: $e");
      return null;
    }
  }

  /// APPLE SIGN IN
  Future<Map<String, dynamic>?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        oauthCredential,
      );

      final User? user = userCredential.user;

      final String fullName =
          '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
              .trim();

      final String? firebaseIdToken = await user?.getIdToken(true);

      log(
        "🚀 FIREBASE ID TOKEN (Apple): \n$firebaseIdToken",
        name: 'SocialAuthService',
      );

      return {
        'provider': 'apple',
        'idToken': firebaseIdToken ?? '',
        'appleIdToken': appleCredential.identityToken ?? '',
        'uid': user?.uid ?? '',
        'email': user?.email ?? '',
        'fullname': fullName.isNotEmpty ? fullName : (user?.displayName ?? ''),
        'profileImage': user?.photoURL ?? '',
      };
    } catch (e) {
      throw Exception('Apple Sign-In Failed: $e');
    }
  }

  /// CURRENT USER
  User? get currentUser => _auth.currentUser;

  /// CHECK LOGIN STATUS
  bool get isLoggedIn => _auth.currentUser != null;

  /// GET FRESH FIREBASE TOKEN
  Future<String?> getFirebaseIdToken() async {
    final token = await _auth.currentUser?.getIdToken(true);
    log(
      "🚀 FIREBASE ID TOKEN (getFirebaseIdToken): \n$token",
      name: 'SocialAuthService',
    );
    return token;
  }

  /// SIGN OUT
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    try {
      await _auth.signOut();
    } catch (_) {}
  }
}
