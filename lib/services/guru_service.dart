import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../utils/constants.dart';

class GuruService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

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

  // GET /api/guru/siswa-bimbingan
  Future<Map<String, dynamic>> getSiswaBimbingan() async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/guru/siswa-bimbingan',
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal memuat data.'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? 'Koneksi gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Kesalahan sistem: $e'};
    }
  }

  // GET /api/guru/siswa-bimbingan/:id/riwayat
  Future<Map<String, dynamic>> getRiwayatSiswa(int siswaId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/guru/siswa-bimbingan/$siswaId/riwayat',
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal memuat riwayat.'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? 'Koneksi gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Kesalahan sistem: $e'};
    }
  }

  // PUT /api/guru/jurnal/:id/validasi
  Future<Map<String, dynamic>> validasiJurnal({
    required int jurnalId,
    required String statusValidasi, // 'approved' | 'rejected'
    String? catatanGuru,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.baseUrl}/guru/jurnal/$jurnalId/validasi',
        data: {
          'status_validasi': statusValidasi,
          if (catatanGuru != null && catatanGuru.isNotEmpty) 'catatan_guru': catatanGuru,
        },
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Validasi gagal.'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? 'Koneksi gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Kesalahan sistem: $e'};
    }
  }
}
