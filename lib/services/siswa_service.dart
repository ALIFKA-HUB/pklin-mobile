import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class SiswaService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Helper function to get token header
  Future<Options> _getAuthOptions() async {
    final token = await _storage.read(key: 'jwt_token');
    return Options(
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      validateStatus: (status) => status! < 500,
    );
  }

  // Get student profile
  Future<Map<String, dynamic>> getProfil() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get(
        '${AppConstants.baseUrl}/siswa/profil',
        options: options,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Gagal mengambil profil.',
        };
      }
    } on DioException catch (e) {
      String msg = 'Koneksi ke server gagal.';
      if (e.response != null && e.response?.data != null) {
        msg = e.response?.data['message'] ?? msg;
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan sistem: $e'};
    }
  }

  // Get student attendance history
  Future<Map<String, dynamic>> getRiwayat({String? bulan, String? tahun}) async {
    try {
      final options = await _getAuthOptions();
      
      final queryParams = <String, dynamic>{};
      if (bulan != null) queryParams['bulan'] = bulan;
      if (tahun != null) queryParams['tahun'] = tahun;

      final response = await _dio.get(
        '${AppConstants.baseUrl}/siswa/riwayat',
        queryParameters: queryParams,
        options: options,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Gagal mengambil riwayat.',
        };
      }
    } on DioException catch (e) {
      String msg = 'Koneksi ke server gagal.';
      if (e.response != null && e.response?.data != null) {
        msg = e.response?.data['message'] ?? msg;
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan sistem: $e'};
    }
  }

  // Clock-in: send photo + GPS coordinates
  Future<Map<String, dynamic>> absenDatang({
    required double latitude,
    required double longitude,
    required String fotoPath,
  }) async {
    try {
      final options = await _getAuthOptions();

      final formData = FormData.fromMap({
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'foto': await MultipartFile.fromFile(fotoPath, filename: 'foto_absen.jpg'),
      });

      final response = await _dio.post(
        '${AppConstants.baseUrl}/siswa/absen-datang',
        data: formData,
        options: Options(
          headers: {
            ...?options.headers,
            'Content-Type': 'multipart/form-data',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      } else {
        // Extract error message from backend validation
        String errorMsg = response.data['message'] ?? 'Absen datang gagal.';
        if (response.data['errors'] != null) {
          final errors = response.data['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMsg = firstError.first.toString();
          }
        }
        return {'success': false, 'message': errorMsg};
      }
    } on DioException catch (e) {
      String msg = 'Koneksi ke server gagal.';
      if (e.response != null && e.response?.data != null) {
        msg = e.response?.data['message'] ?? msg;
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan sistem: $e'};
    }
  }

  // Clock-out: send journal text + photo
  Future<Map<String, dynamic>> absenPulang({
    required String teksJurnal,
    required String fotoPath,
  }) async {
    try {
      final options = await _getAuthOptions();

      final formData = FormData.fromMap({
        'teks_jurnal': teksJurnal,
        'foto_jurnal': await MultipartFile.fromFile(fotoPath, filename: 'foto_jurnal.jpg'),
      });

      final response = await _dio.post(
        '${AppConstants.baseUrl}/siswa/absen-pulang',
        data: formData,
        options: Options(
          headers: {
            ...?options.headers,
            'Content-Type': 'multipart/form-data',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      } else {
        String errorMsg = response.data['message'] ?? 'Absen pulang gagal.';
        return {'success': false, 'message': errorMsg};
      }
    } on DioException catch (e) {
      String msg = 'Koneksi ke server gagal.';
      if (e.response != null && e.response?.data != null) {
        msg = e.response?.data['message'] ?? msg;
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan sistem: $e'};
    }
  }
}


