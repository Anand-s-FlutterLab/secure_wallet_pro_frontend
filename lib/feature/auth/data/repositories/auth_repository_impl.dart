import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_models.dart';
import '../services/firebase_auth_service.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    try {
      // Prepare Authorization header with Firebase ID token if present
      final Map<String, dynamic> headers = {};
      if (request.firebaseToken != null && request.firebaseToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${request.firebaseToken}';
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: request.toJson(),
        options: Options(
          headers: headers.isEmpty ? null : headers,
        ),
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      } else {
        return LoginResponse(
          success: false,
          message: 'Login failed. Please try again.',
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Login failed. Please try again.';
      
      if (e.response?.statusCode == 401) {
        errorMessage = 'Invalid email or password.';
      } else if (e.response?.statusCode == 400) {
        errorMessage = 'Please check your email and password.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout. Please check your internet connection.';
      }

      return LoginResponse(
        success: false,
        message: errorMessage,
      );
    } catch (e) {
      return LoginResponse(
        success: false,
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  @override
  Future<String?> authenticateWithFirebase(String email, String password) async {
    try {
      return await _firebaseAuthService.signInWithEmailAndPassword(email, password);
    } catch (e) {
      throw Exception('Firebase authentication failed: ${e.toString()}');
    }
  }
}