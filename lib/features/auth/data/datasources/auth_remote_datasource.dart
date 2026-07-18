import 'package:google_sign_in/google_sign_in.dart';
import '../models/auth_session_model.dart';

class AuthRemoteDataSource {
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSource({required this.googleSignIn});

  Future<AuthSessionModel> signInWithGoogle() async {
    final account = await googleSignIn.signIn();

    if (account == null) {
      throw Exception('Sign-in canceled by user');
    }

    final authentication = await account.authentication;
    final idToken = authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google ID token not available');
    }

    return AuthSessionModel(
      userId: account.id,
      idToken: idToken,
    );
  }

  Future<AuthSessionModel?> restoreSession() async {
    final account = await googleSignIn.signInSilently();

    if (account == null) {
      return null;
    }

    final authentication = await account.authentication;
    final idToken = authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      return null;
    }

    return AuthSessionModel(
      userId: account.id,
      idToken: idToken,
    );
  }

  Future<void> signOut() async {
    await googleSignIn.signOut();
  }
}
