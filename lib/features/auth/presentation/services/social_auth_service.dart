import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<Map<String, String>?> signInWithGoogle() async {
    try {
      await GoogleSignIn.instance.initialize(
        serverClientId:
            "604178481422-nfp7r2ublsccsu4hue9pcq5f96m4ia4q.apps.googleusercontent.com",
      );

      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance
          .authenticate();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final String? firebaseIdToken = await userCredential.user?.getIdToken();

      return {
        'idToken': firebaseIdToken ?? '',
        'googleIdToken': googleAuth.idToken ?? '',
        'email': userCredential.user?.email ?? '',
        'uid': userCredential.user?.uid ?? '',
        'fullname': userCredential.user?.displayName ?? '',
        'profileImage': userCredential.user?.photoURL ?? '',
      };
    } catch (e) {
      print('Error signing in with Google: $e');
      rethrow;
    }
  }

  Future<Map<String, String>?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final AuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final String? firebaseIdToken = await userCredential.user?.getIdToken();

      return {
        'idToken': firebaseIdToken ?? '',
        'appleIdToken': appleCredential.identityToken ?? '',
        'email': userCredential.user?.email ?? '',
        'uid': userCredential.user?.uid ?? '',
        'fullname': userCredential.user?.displayName ?? '',
        'profileImage': userCredential.user?.photoURL ?? '',
      };
    } catch (e) {
      print('Error signing in with Apple: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn.instance.signOut();
  }
}
