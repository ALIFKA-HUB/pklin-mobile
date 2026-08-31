import 'package:flutter/material.dart';
import '../services/guru_service.dart';

class GuruViewModel extends ChangeNotifier {
  final GuruService _guruService = GuruService();

  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> _siswaBimbingan = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<dynamic> get siswaBimbingan => _siswaBimbingan;
  int get totalPending => _siswaBimbingan.fold<int>(
        0,
        (sum, s) => sum + ((s['pending_count'] ?? 0) as int),
      );

  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _guruService.getSiswaBimbingan();
      if (result['success'] == true) {
        _siswaBimbingan = result['data'] as List<dynamic>;
      } else {
        _errorMessage = result['message'];
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async => await fetchData();
}
