import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/security_manager.dart';

class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Sign in with email and password using Firebase Authentication
  /// Returns the Firebase ID token if successful, null otherwise
  Future<String?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Get the ID token from the user
      final String? idToken = await userCredential.user?.getIdToken();
      return idToken;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth specific errors
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      // Handle other errors
      throw Exception('An unexpected error occurred during authentication: ${e.toString()}');
    }
  }

  /// Get current user's ID token
  Future<String?> getCurrentUserIdToken() async {
    try {
      final User? currentUser = _firebaseAuth.currentUser;
      if (currentUser != null) {
        return await currentUser.getIdToken();
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get current user token: ${e.toString()}');
    }
  }

  /// Get current user
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Sign out from Firebase
  Future<void> signOut() async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      await _firebaseAuth.signOut();
      
      if (currentUser != null) {
        await SecurityManager.instance.clearAllSecrets();
      }
    } catch (e) {
      throw Exception('Failed to sign out: ${e.toString()}');
    }
  }

  /// Check if user is currently signed in
  bool isUserSignedIn() {
    return _firebaseAuth.currentUser != null;
  }

  /// Handle Firebase Auth exceptions and convert them to user-friendly messages
  String _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed: ${e.message ?? 'Unknown error'}';
    }
  }
}
