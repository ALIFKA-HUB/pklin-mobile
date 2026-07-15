import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/constants.dart';

/// Full detail view for a single journal/attendance entry.
class DetailJurnalView extends StatelessWidget {
  final Map<String, dynamic> data;

  const DetailJurnalView({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final status = data['status_validasi'] as String? ?? 'pending';
    final tanggal = data['tanggal'] as String?;
    final jamDatang = _formatTime(data['jam_datang']);
    final jamPulang = _formatTime(data['jam_pulang']);
    final teksJurnal = data['teks_jurnal'] as String?;
    final catatanGuru = data['catatan_guru'] as String?;
    final fotoDatang = data['foto_datang'] as String?;
    final fotoJurnal = data['foto_jurnal'] as String?;

    String tanggalLabel = tanggal ?? '-';
    final dateObj = DateTime.tryParse(tanggal ?? '');
    if (dateObj != null) {
      tanggalLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateObj);
    }

    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: const Text('Detail Jurnal'),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status badge + date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tanggalLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.inkNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildStatusBadge(status),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Time info
            _buildSectionCard(
              title: 'Waktu Presensi',
              child: Row(
                children: [
                  Expanded(child: _buildTimeItem('Jam Datang', jamDatang, Icons.login_rounded, AppConstants.verifiedTeal)),
                  Container(width: 1, height: 40, color: Colors.grey.shade200),
                  Expanded(child: _buildTimeItem('Jam Pulang', jamPulang, Icons.logout_rounded, AppConstants.signalAmber)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Journal text
            if (teksJurnal != null && teksJurnal.isNotEmpty)
              _buildSectionCard(
                title: 'Laporan Jurnal',
                child: Text(
                  teksJurnal,
                  style: const TextStyle(fontSize: 14, color: AppConstants.graphite, height: 1.6),
                ),
              ),

            // Teacher note (shown when rejected/approved with note)
            if (catatanGuru != null && catatanGuru.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Catatan Guru',
                titleColor: status == 'rejected' ? AppConstants.rejectRust : AppConstants.inkNavy,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      status == 'rejected' ? Icons.feedback_rounded : Icons.comment_rounded,
                      size: 18,
                      color: status == 'rejected' ? AppConstants.rejectRust : AppConstants.inkNavy,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        catatanGuru,
                        style: TextStyle(
                          fontSize: 14,
                          color: status == 'rejected' ? AppConstants.rejectRust : AppConstants.graphite,
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Photos
            if (fotoDatang != null || fotoJurnal != null) ...[
              const SizedBox(height: 16),
              _buildSectionCard(
                title: 'Dokumentasi',
                child: Column(
                  children: [
                    if (fotoDatang != null)
                      _buildPhotoItem('Foto Absen Datang', fotoDatang),
                    if (fotoJurnal != null) ...[
                      if (fotoDatang != null) const SizedBox(height: 12),
                      _buildPhotoItem('Foto Bukti Aktivitas', fotoJurnal),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    Color titleColor = AppConstants.inkNavy,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: titleColor.withValues(alpha: 0.7),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTimeItem(String label, String time, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        const SizedBox(height: 2),
        Text(
          time,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildPhotoItem(String label, String path) {
    // Path is relative like 'uploads/filename.jpg' — construct URL from base
    final fullUrl = path.startsWith('http') ? path : '${AppConstants.baseUrl.replaceAll('/api', '')}/$path';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            fullUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (e, error, s) => Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Icon(Icons.broken_image_outlined, color: Colors.grey, size: 40),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'approved':
        color = AppConstants.verifiedTeal;
        label = 'DISETUJUI';
        break;
      case 'rejected':
        color = AppConstants.rejectRust;
        label = 'DITOLAK';
        break;
      default:
        color = AppConstants.signalAmber;
        label = 'MENUNGGU VALIDASI';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
          fontFamily: 'monospace',
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  String _formatTime(dynamic rawTime) {
    if (rawTime == null) return '--:--';
    final dt = DateTime.tryParse(rawTime.toString());
    if (dt == null) return '--:--';
    return DateFormat('HH:mm').format(dt.toLocal());
  }
}
