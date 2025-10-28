import 'package:google_sign_in/google_sign_in.dart';
import 'dart:io';

class GoogleUserProfile {
  final String email;
  final String? displayName;

  GoogleUserProfile({required this.email, required this.displayName});
}

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      // Add more scopes if needed in future
    ],
    // For iOS, we can specify the client ID directly if needed
    clientId: Platform.isIOS ? '423171971719-1qu10t8eie7ountfnhuqtpld6lfn3vfg.apps.googleusercontent.com' : null,
  );

  /// Ensures any cached Google session is cleared so the account picker appears
  static Future<void> prepareFreshSignIn() async {
    try {
      // signOut signs the current user out of the app
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      // disconnect revokes previous consent so the chooser is shown again
      await _googleSignIn.disconnect();
    } catch (_) {}
  }

  static Future<GoogleUserProfile?> signInWithGoogle() async {
    try {
      print('Starting Google sign-in...');
      print('GoogleSignIn configuration: ${_googleSignIn.toString()}');
      
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      print('Google sign-in result: ${account?.email}');
      
      if (account == null) {
        print('User cancelled Google sign-in');
        return null; // user cancelled
      }
      
      final String email = account.email;
      final String? name = account.displayName;
      print('Google sign-in successful: $email, $name');
      
      return GoogleUserProfile(email: email, displayName: name);
    } catch (e, stackTrace) {
      print('Google sign-in error: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Let the calling code handle the error
    }
  }

  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}
  }
}


