import 'package:flutter/material.dart';
import '../services/siswa_service.dart';

class SiswaViewModel extends ChangeNotifier {
  final SiswaService _siswaService = SiswaService();

  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? _profilData;
  List<dynamic> _riwayatData = [];

  Map<String, dynamic>? _absenHariIni;
  int _totalHadir = 0;
  int _totalIzin = 0;
  int _totalSakit = 0;
  int _totalDisetujui = 0;
  int _totalPending = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Map<String, dynamic>? get profilData => _profilData;
  List<dynamic> get riwayatData => _riwayatData;
  Map<String, dynamic>? get absenHariIni => _absenHariIni;
  
  int get totalHadir => _totalHadir;
  int get totalIzin => _totalIzin;
  int get totalSakit => _totalSakit;
  int get totalDisetujui => _totalDisetujui;
  int get totalPending => _totalPending;

  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch data in parallel
      final results = await Future.wait([
        _siswaService.getProfil(),
        _siswaService.getRiwayat(), // Without params, API uses current month and year
      ]);

      final profilResult = results[0];
      final riwayatResult = results[1];

      if (profilResult['success']) {
        _profilData = profilResult['data'];
      } else {
        _errorMessage = profilResult['message'];
      }

      if (riwayatResult['success']) {
        _riwayatData = riwayatResult['data'] as List<dynamic>;
        _calculateAggregates();
      } else {
        _errorMessage ??= riwayatResult['message'];
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateAggregates() {
    _totalHadir = 0;
    _totalIzin = 0;
    _totalSakit = 0;
    _totalDisetujui = 0;
    _totalPending = 0;

    // Get today's local date string (YYYY-MM-DD)
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    _absenHariIni = null;

    for (var item in _riwayatData) {
      final statusKehadiran = item['status_kehadiran'] ?? 'hadir';
      if (statusKehadiran == 'izin') {
        _totalIzin++;
      } else if (statusKehadiran == 'sakit') {
        _totalSakit++;
      } else {
        _totalHadir++;
      }

      // Calculate Status
      if (item['status_validasi'] == 'approved') {
        _totalDisetujui++;
      } else if (item['status_validasi'] == 'pending') {
        _totalPending++;
      }

      // Check if it's today's attendance
      if (item['tanggal'] == todayStr) {
        _absenHariIni = item;
      }
    }
  }

  // Reload action
  Future<void> refresh() async {
    await fetchData();
  }
}
