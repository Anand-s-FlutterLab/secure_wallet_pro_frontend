import '../../data/models/login_models.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase(this._authRepository);

  Future<LoginResponse> execute(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return LoginResponse(
        success: false,
        message: 'Please fill in all fields.',
        data: Data(
          requiresTwoFactor: false,
          user: User(uid: "", email: email, emailVerified: false),
          message: "Please fill in all fields.",
        ),
        timestamp: DateTime.now(),
      );
    }

    if (!_isValidEmail(email)) {
      return LoginResponse(
        success: false,
        message: 'Please enter a valid email address.',
        data: Data(
          requiresTwoFactor: false,
          user: User(uid: "", email: email, emailVerified: false),
          message: 'Please enter a valid email address.',
        ),
        timestamp: DateTime.now(),
      );
    }

    try {
      // Step 1: Authenticate with Firebase first
      final firebaseToken = await _authRepository.authenticateWithFirebase(email.trim(), password);
      
      if (firebaseToken == null) {
        return LoginResponse(
          success: false,
          message: 'Firebase authentication failed. Please check your credentials.',
          data: Data(
            requiresTwoFactor: false,
            user: User(uid: "", email: email, emailVerified: false),
            message: 'Firebase authentication failed.',
          ),
          timestamp: DateTime.now(),
        );
      }

      // Step 2: Call backend API with Firebase token
      final request = LoginRequest(
        email: email.trim(), 
        password: password,
        firebaseToken: firebaseToken,
      );

      final loginResponse = await _authRepository.login(request);
      
      return loginResponse;
    } catch (e) {
      return LoginResponse(
        success: false,
        message: e.toString().replaceFirst('Exception: ', ''),
        data: Data(
          requiresTwoFactor: false,
          user: User(uid: "", email: email, emailVerified: false),
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
        timestamp: DateTime.now(),
      );
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
