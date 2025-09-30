import '../../data/models/login_models.dart';

abstract class AuthRepository {
  Future<LoginResponse> login(LoginRequest request);
  Future<String?> authenticateWithFirebase(String email, String password);
}
