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
  // Get today's attendance & leave status
  Future<Map<String, dynamic>> getAbsenStatus() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get(
        '${AppConstants.baseUrl}/siswa/absen-status',
        options: options,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      } else {
        return {'success': false, 'message': response.data['message'] ?? 'Gagal mengambil status absen.'};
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

  // Submit leave / sick request
  Future<Map<String, dynamic>> ajukanIzin({
    required String jenisIzin, // 'izin' or 'sakit'
    required String keterangan,
    String? fotoBuktiPath,
  }) async {
    try {
      final options = await _getAuthOptions();

      final map = <String, dynamic>{
        'jenis_izin': jenisIzin,
        'keterangan': keterangan,
      };

      if (fotoBuktiPath != null && fotoBuktiPath.isNotEmpty) {
        map['foto_bukti'] = await MultipartFile.fromFile(
          fotoBuktiPath,
          filename: 'bukti_izin.jpg',
        );
      }

      final formData = FormData.fromMap(map);

      final response = await _dio.post(
        '${AppConstants.baseUrl}/siswa/ajukan-izin',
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
        String errorMsg = response.data['message'] ?? 'Gagal mengajukan izin.';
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

  // Revise rejected journal
  Future<Map<String, dynamic>> revisiJurnal({
    required int idJurnal,
    required String teksJurnal,
    String? fotoJurnalPath,
  }) async {
    try {
      final options = await _getAuthOptions();

      final map = <String, dynamic>{
        'teks_jurnal': teksJurnal,
      };

      if (fotoJurnalPath != null && fotoJurnalPath.isNotEmpty) {
        map['foto_jurnal'] = await MultipartFile.fromFile(
          fotoJurnalPath,
          filename: 'foto_jurnal_revisi.jpg',
        );
      }

      final formData = FormData.fromMap(map);

      final response = await _dio.put(
        '${AppConstants.baseUrl}/siswa/revisi-jurnal/$idJurnal',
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
        String errorMsg = response.data['message'] ?? 'Gagal merevisi jurnal.';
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
}


