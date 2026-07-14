import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Login handler
  Future<Map<String, dynamic>> login(String nomorInduk, String password) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/login',
        data: {
          'nomor_induk': nomorInduk,
          'password': password,
        },
        options: Options(
          headers: {'Accept': 'application/json'},
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        final userData = response.data['user'];

        // Save token to secure storage
        await _storage.write(key: 'jwt_token', value: token);
        await _storage.write(key: 'user_role', value: userData['role']);

        final user = User.fromJson(userData);
        return {
          'success': true,
          'user': user,
          'token': token,
        };
      } else {
        final errorMsg = response.data['message'] ?? 'Login gagal, silakan coba lagi.';
        return {
          'success': false,
          'message': errorMsg,
        };
      }
    } on DioException catch (e) {
      String msg = 'Koneksi ke server gagal.';
      if (e.response != null && e.response?.data != null) {
        msg = e.response?.data['message'] ?? msg;
      }
      return {
        'success': false,
        'message': msg,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan sistem: $e',
      };
    }
  }

  // Check if token exists
  Future<bool> hasToken() async {
    final token = await _storage.read(key: 'jwt_token');
    return token != null && token.isNotEmpty;
  }

  // Get token
  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  // Get role
  Future<String?> getRole() async {
    return await _storage.read(key: 'user_role');
  }

  // Logout handler
  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
    await _storage.delete(key: 'user_role');
  }
}
