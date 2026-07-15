import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/location_service.dart';
import '../../services/siswa_service.dart';
import '../../utils/constants.dart';
import 'camera_view.dart';

/// Clock-In wizard screen: GPS → Camera → Confirm → Submit.
class ClockInView extends StatefulWidget {
  const ClockInView({super.key});

  @override
  State<ClockInView> createState() => _ClockInViewState();
}

class _ClockInViewState extends State<ClockInView> {
  final LocationService _locationService = LocationService();
  final SiswaService _siswaService = SiswaService();

  // State
  bool _isLoadingGPS = true;
  bool _isSubmitting = false;
  String? _gpsError;
  double? _latitude;
  double? _longitude;
  String? _fotoPath;
  String? _submitError;
  bool _submitSuccess = false;

  @override
  void initState() {
    super.initState();
    _fetchGPS();
  }

  Future<void> _fetchGPS() async {
    setState(() {
      _isLoadingGPS = true;
      _gpsError = null;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _isLoadingGPS = false;
      });
    } on LocationException catch (e) {
      setState(() {
        _gpsError = e.message;
        _isLoadingGPS = false;
      });
    } catch (e) {
      setState(() {
        _gpsError = 'Terjadi kesalahan saat mengambil lokasi GPS.';
        _isLoadingGPS = false;
      });
    }
  }

  Future<void> _openCamera() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const CameraView()),
    );

    if (result != null && mounted) {
      setState(() {
        _fotoPath = result;
        _submitError = null;
      });
    }
  }

  Future<void> _submitAbsen() async {
    if (_latitude == null || _longitude == null || _fotoPath == null) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final result = await _siswaService.absenDatang(
      latitude: _latitude!,
      longitude: _longitude!,
      fotoPath: _fotoPath!,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        if (result['success'] == true) {
          _submitSuccess = true;
        } else {
          _submitError = result['message'] ?? 'Absen datang gagal.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: const Text('Clock In — Absen Datang'),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _submitSuccess ? _buildSuccessView() : _buildWizardBody(),
    );
  }

  Widget _buildWizardBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== Step 1: GPS Location =====
          _buildStepHeader(1, 'Lokasi GPS', _isLoadingGPS ? null : (_gpsError == null)),
          const SizedBox(height: 12),
          _buildGPSCard(),

          const SizedBox(height: 28),

          // ===== Step 2: Camera =====
          _buildStepHeader(2, 'Foto Kehadiran', _fotoPath != null),
          const SizedBox(height: 12),
          _buildCameraCard(),

          const SizedBox(height: 28),

          // ===== Step 3: Confirm & Submit =====
          _buildStepHeader(3, 'Konfirmasi & Kirim', _submitSuccess),
          const SizedBox(height: 12),
          _buildSubmitCard(),
        ],
      ),
    );
  }

  Widget _buildStepHeader(int step, String title, bool? isCompleted) {
    Color circleColor;
    IconData icon;

    if (isCompleted == null) {
      // Loading
      circleColor = AppConstants.signalAmber;
      icon = Icons.hourglass_top_rounded;
    } else if (isCompleted) {
      circleColor = AppConstants.verifiedTeal;
      icon = Icons.check_rounded;
    } else {
      circleColor = Colors.grey.shade400;
      icon = Icons.circle_outlined;
    }

    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: circleColor,
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          'Langkah $step: $title',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppConstants.inkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildGPSCard() {
    if (_isLoadingGPS) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Row(
            children: [
              SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: AppConstants.inkNavy)),
              SizedBox(width: 16),
              Expanded(child: Text('Mencari lokasi GPS...', style: TextStyle(color: AppConstants.graphite))),
            ],
          ),
        ),
      );
    }

    if (_gpsError != null) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: AppConstants.rejectRust.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.location_off_rounded, color: AppConstants.rejectRust),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_gpsError!, style: const TextStyle(color: AppConstants.rejectRust, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _fetchGPS,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba Lagi'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Success
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppConstants.verifiedTeal.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.location_on_rounded, color: AppConstants.verifiedTeal, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lokasi berhasil didapatkan',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.verifiedTeal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lat: ${_latitude!.toStringAsFixed(6)}, Lon: ${_longitude!.toStringAsFixed(6)}',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppConstants.graphite),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraCard() {
    final gpsReady = _latitude != null && _longitude != null;

    if (_fotoPath != null) {
      // Show captured photo preview
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.file(
                File(_fotoPath!),
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: _openCamera,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Ambil Ulang Foto'),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.camera_alt_outlined, size: 48, color: gpsReady ? AppConstants.inkNavy : Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              gpsReady ? 'Siap mengambil foto kehadiran.' : 'Menunggu lokasi GPS terlebih dahulu...',
              textAlign: TextAlign.center,
              style: TextStyle(color: gpsReady ? AppConstants.graphite : Colors.grey.shade400),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: gpsReady ? _openCamera : null,
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('BUKA KAMERA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitCard() {
    final isReady = _latitude != null && _longitude != null && _fotoPath != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Error banner
        if (_submitError != null)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.rejectRust.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppConstants.rejectRust.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: AppConstants.rejectRust),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _submitError!,
                    style: const TextStyle(color: AppConstants.rejectRust, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),

        // Submit button
        SizedBox(
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.signalAmber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: isReady && !_isSubmitting ? _submitAbsen : null,
            child: _isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  )
                : const Text('KIRIM ABSENSI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppConstants.verifiedTeal.withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.check_circle_rounded, size: 64, color: AppConstants.verifiedTeal),
            ),
            const SizedBox(height: 24),
            const Text(
              'Absen Datang Berhasil!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kehadiran Anda berhasil tercatat dan sedang menunggu validasi guru.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppConstants.graphite, fontSize: 14),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('KEMBALI KE DASHBOARD'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
