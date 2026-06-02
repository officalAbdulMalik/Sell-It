import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialAuthService {
  SocialAuthService();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String webClientId =
      "1023530107728-n7aan2l6b1qrip0nvlrg1ul4obpipea5.apps.googleusercontent.com";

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

      print("🚀 FIREBASE ID TOKEN:");
      print(idToken);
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
    return await _auth.currentUser?.getIdToken(true);
  }

  /// SIGN OUT
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    await _auth.signOut();
  }
}
