import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/siswa_service.dart';
import '../../utils/constants.dart';

class RevisiJurnalView extends StatefulWidget {
  final Map<String, dynamic> jurnalData;

  const RevisiJurnalView({super.key, required this.jurnalData});

  @override
  State<RevisiJurnalView> createState() => _RevisiJurnalViewState();
}

class _RevisiJurnalViewState extends State<RevisiJurnalView> {
  final SiswaService _siswaService = SiswaService();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _teksController;

  String? _newFotoPath;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _teksController = TextEditingController(text: widget.jurnalData['teks_jurnal'] ?? '');
  }

  @override
  void dispose() {
    _teksController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _newFotoPath = image.path;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil foto: $e')),
        );
      }
    }
  }

  Future<void> _submitRevisi() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final int idJurnal = widget.jurnalData['id'] as int;
    final result = await _siswaService.revisiJurnal(
      idJurnal: idJurnal,
      teksJurnal: _teksController.text.trim(),
      fotoJurnalPath: _newFotoPath,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jurnal berhasil direvisi! Status dikembalikan ke Menunggu Validasi.'),
          backgroundColor: AppConstants.verifiedTeal,
        ),
      );
      Navigator.pop(context, true);
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Gagal mengirim revisi jurnal.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final catatanGuru = widget.jurnalData['catatan_guru'];
    final oldFotoJurnal = widget.jurnalData['foto_jurnal'];

    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: const Text('Revisi Laporan Jurnal'),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Alasan Penolakan Guru Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: AppConstants.rejectRust.withValues(alpha: 0.05),
                elevation: 0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppConstants.rejectRust.withValues(alpha: 0.3)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.feedback_rounded, color: AppConstants.rejectRust, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Catatan Penolakan dari Guru:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppConstants.rejectRust,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        catatanGuru != null && catatanGuru.toString().isNotEmpty
                            ? catatanGuru.toString()
                            : 'Guru tidak menyertakan catatan khusus. Silakan perbaiki isi laporan kegiatan atau foto aktivitas Anda.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppConstants.graphite,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Form Edit Teks Jurnal
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Perbaikan Deskripsi Aktivitas',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.inkNavy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _teksController,
                        maxLines: 5,
                        maxLength: 1000,
                        decoration: InputDecoration(
                          hintText: 'Tuliskan perbaikan laporan kegiatan harian PKL...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().length < 10) {
                            return 'Laporan kegiatan minimal 10 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Foto Aktivitas Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Foto Bukti Aktivitas',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.inkNavy,
                            ),
                          ),
                          Text(
                            _newFotoPath != null ? '(Foto Baru)' : '(Foto Saat Ini)',
                            style: TextStyle(
                              fontSize: 12,
                              color: _newFotoPath != null ? AppConstants.verifiedTeal : Colors.grey.shade500,
                              fontWeight: _newFotoPath != null ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_newFotoPath != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_newFotoPath!),
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ] else if (oldFotoJurnal != null && oldFotoJurnal.toString().isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            'http://localhost:8000/$oldFotoJurnal',
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 120,
                              color: Colors.grey.shade200,
                              child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(_newFotoPath == null ? 'Ambil Foto Baru (Ganti Foto)' : 'Ganti Foto Lagi'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.rejectRust.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppConstants.rejectRust.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppConstants.rejectRust, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppConstants.rejectRust, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Submit Revisi Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRevisi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.inkNavy,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        'KIRIM REVISI JURNAL',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
