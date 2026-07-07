import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:developer';

class SocialAuthService {
  SocialAuthService();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String webClientId =
      "283848642540-0bm79mhp8clsr990203nnmvinsgqdpij.apps.googleusercontent.com";

  Future<void> signInWithGoogle() async {
    try {
      print("🚀 Starting Google Sign-In");

      // Initialize
      await GoogleSignIn.instance.initialize(serverClientId: webClientId);
      print("✅ GoogleSignIn initialized");

      // Sign in
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      print("👤 Google User: ${googleUser.email}");

      // Auth tokens
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print("🔑 Google ID Token: ${googleAuth.idToken}");

      // Firebase credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      print("🔥 Signing in with Firebase...");

      final userCredential = await _auth.signInWithCredential(credential);

      print("✅ Firebase login success");

      print("👤 UID: ${userCredential.user?.uid}");
      print("📧 Email: ${userCredential.user?.email}");

      // Firebase ID token (THIS is for backend)
      final idToken = await userCredential.user?.getIdToken(true);

      log("🚀 FIREBASE ID TOKEN: \n$idToken", name: 'SocialAuthService');
    } catch (e) {
      print("❌ Google Sign-In Error: $e");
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

    await _auth.signOut();
  }
}
