// auth_provider.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: "785935739730-a720l7etvdgreqgkma6974jo7im69b6f.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // user cancelled

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      rethrow;
    }
  }

  /// Send magic link to email
  Future<void> sendMagicLink({
    required String email,
    required ActionCodeSettings actionCodeSettings,
  }) async {
    await _auth.sendSignInLinkToEmail(
      email: email,
      actionCodeSettings: actionCodeSettings,
    );
    // Important: store `email` locally (e.g. SharedPreferences), so when the link is opened you know what email to use.
  }

  /// Complete sign-in when user clicks the magic link
  Future<UserCredential?> signInWithEmailLink({
    required String email,
    required String emailLink,
  }) async {
    if (_auth.isSignInWithEmailLink(emailLink)) {
      return await _auth.signInWithEmailLink(
        email: email,
        emailLink: emailLink,
      );
    } else {
      throw FirebaseAuthException(
          code: 'INVALID_EMAIL_LINK',
          message: 'Provided link is not a valid email sign‑in link');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
