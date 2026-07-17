import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/siswa_service.dart';
import '../../utils/constants.dart';
import 'package:image_picker/image_picker.dart';

/// Clock-Out wizard screen: Write journal + Take photo → Submit.
class ClockOutView extends StatefulWidget {
  const ClockOutView({super.key});

  @override
  State<ClockOutView> createState() => _ClockOutViewState();
}

class _ClockOutViewState extends State<ClockOutView> {
  final SiswaService _siswaService = SiswaService();
  final TextEditingController _jurnalController = TextEditingController();
  final int _minChars = 10;

  String? _fotoPath;
  bool _isSubmitting = false;
  String? _submitError;
  bool _submitSuccess = false;

  bool get _isFormValid =>
      _jurnalController.text.trim().length >= _minChars && _fotoPath != null;

  @override
  void dispose() {
    _jurnalController.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.back, // Prefer back camera for clock-out activity photo
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _fotoPath = image.path;
          _submitError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka kamera bawaan: $e')),
        );
      }
    }
  }

  Future<void> _submitJurnal() async {
    if (!_isFormValid) return;

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final result = await _siswaService.absenPulang(
      teksJurnal: _jurnalController.text.trim(),
      fotoPath: _fotoPath!,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        if (result['success'] == true) {
          _submitSuccess = true;
        } else {
          _submitError = result['message'] ?? 'Absen pulang gagal.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: const Text('Clock Out — Isi Jurnal'),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _submitSuccess ? _buildSuccessView() : _buildFormBody(),
    );
  }

  Widget _buildFormBody() {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== Jurnal Section =====
              Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _jurnalController.text.trim().length >= _minChars
                          ? AppConstants.verifiedTeal
                          : AppConstants.inkNavy,
                    ),
                    child: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Laporan Jurnal Harian',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.inkNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextField(
                        controller: _jurnalController,
                        maxLines: 6,
                        maxLength: 1000,
                        textInputAction: TextInputAction.newline,
                        inputFormatters: [LengthLimitingTextInputFormatter(1000)],
                        decoration: InputDecoration(
                          hintText: 'Tuliskan kegiatan hari ini...\n\nContoh: Hari ini saya mempelajari cara penggunaan mesin fotokopi dan membantu staf administrasi dalam pengarsipan dokumen.',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          border: InputBorder.none,
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      // Character counter
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AnimatedOpacity(
                            opacity: _jurnalController.text.trim().length < _minChars ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              'Minimal $_minChars karakter',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                            ),
                          ),
                          Text(
                            '${_jurnalController.text.length}/1000',
                            style: TextStyle(
                              fontSize: 12,
                              color: _jurnalController.text.trim().length >= _minChars
                                  ? AppConstants.verifiedTeal
                                  : Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ===== Foto Section =====
              Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _fotoPath != null ? AppConstants.verifiedTeal : AppConstants.inkNavy,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Foto Bukti Aktivitas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.inkNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _fotoPath != null ? _buildPhotoPreview() : _buildCameraPlaceholder(),

              const SizedBox(height: 28),

              // ===== Error Banner =====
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
                          style: const TextStyle(
                            color: AppConstants.rejectRust,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Bottom Submit Button (fixed)
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.verifiedTeal,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isFormValid && !_isSubmitting ? _submitJurnal : null,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : const Text(
                        'KIRIM JURNAL & PULANG',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCameraPlaceholder() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.add_a_photo_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Ambil foto sebagai bukti aktivitas hari ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openCamera,
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('BUKA KAMERA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPreview() {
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
              height: 200,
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

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppConstants.verifiedTeal.withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.task_alt_rounded, size: 64, color: AppConstants.verifiedTeal),
            ),
            const SizedBox(height: 24),
            const Text(
              'Jurnal & Absen Pulang Berhasil!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Data jurnal harian Anda telah tersimpan dan menunggu validasi dari guru pembimbing.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppConstants.graphite, fontSize: 14),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, height: 48,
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
