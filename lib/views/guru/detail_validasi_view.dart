import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/guru_service.dart';
import '../../utils/constants.dart';

/// Detail view for a journal entry — shows all info + approve/reject actions.
class DetailValidasiView extends StatefulWidget {
  final Map<String, dynamic> jurnalData;
  final String namaSiswa;

  const DetailValidasiView({
    super.key,
    required this.jurnalData,
    required this.namaSiswa,
  });

  @override
  State<DetailValidasiView> createState() => _DetailValidasiViewState();
}

class _DetailValidasiViewState extends State<DetailValidasiView> {
  final GuruService _guruService = GuruService();
  final TextEditingController _catatanController = TextEditingController();

  bool _isSubmitting = false;
  String? _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.jurnalData['status_validasi'] as String? ?? 'pending';
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  // ─── 1.19.4: Submit validation (approve or reject) ─────────────────────────
  Future<void> _submitValidasi(String status) async {
    setState(() => _isSubmitting = true);

    final result = await _guruService.validasiJurnal(
      jurnalId: widget.jurnalData['id'] as int,
      statusValidasi: status,
      catatanGuru:
          status == 'rejected' ? _catatanController.text.trim() : null,
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      setState(() => _currentStatus = status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? 'Jurnal berhasil disetujui!'
                : 'Jurnal berhasil ditolak.',
          ),
          backgroundColor:
              status == 'approved' ? AppConstants.verifiedTeal : AppConstants.rejectRust,
        ),
      );
      Navigator.pop(context, true); // signal refresh to parent
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Validasi gagal.'),
          backgroundColor: AppConstants.rejectRust,
        ),
      );
    }
  }

  // ─── 1.19.5: Confirmation dialog before approve/reject ───────────────────────
  Future<void> _showConfirmDialog(String action) async {
    final isApprove = action == 'approved';

    // If rejecting, show bottom sheet for rejection reason first
    if (!isApprove) {
      await _showRejectSheet();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppConstants.verifiedTeal),
            SizedBox(width: 8),
            Text('Setujui Jurnal?'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menyetujui jurnal ${widget.namaSiswa} ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('BATAL', style: TextStyle(color: AppConstants.graphite)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.verifiedTeal),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('SETUJUI'),
          ),
        ],
      ),
    );

    if (confirmed == true) await _submitValidasi('approved');
  }

  Future<void> _showRejectSheet() async {
    _catatanController.clear();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.cancel_rounded, color: AppConstants.rejectRust),
                  SizedBox(width: 8),
                  Text(
                    'Alasan Penolakan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.inkNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _catatanController,
                maxLines: 4,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Tuliskan alasan penolakan untuk siswa...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: AppConstants.paperMist,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('BATAL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.rejectRust,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _submitValidasi('rejected');
                      },
                      child: const Text('TOLAK JURNAL'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final data = widget.jurnalData;
    final tanggal = data['tanggal'] as String?;
    final jamDatang = _formatTime(data['jam_datang']);
    final jamPulang = _formatTime(data['jam_pulang']);
    final teksJurnal = data['teks_jurnal'] as String?;
    final catatanGuru = data['catatan_guru'] as String?;
    final fotoDatang = data['foto_datang'] as String?;
    final fotoJurnal = data['foto_jurnal'] as String?;
    final lat = data['latitude_datang'];
    final lon = data['longitude_datang'];

    String tanggalLabel = tanggal ?? '-';
    final dateObj = DateTime.tryParse(tanggal ?? '');
    if (dateObj != null) {
      tanggalLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateObj);
    }

    final isAlreadyValidated = _currentStatus != 'pending';

    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: Text('Jurnal — ${widget.namaSiswa}'),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date + Status badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    tanggalLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.inkNavy,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(_currentStatus ?? 'pending'),
              ],
            ),

            const SizedBox(height: 20),

            // Time
            _buildSection(
              title: 'Waktu Presensi',
              child: Row(
                children: [
                  Expanded(
                    child: _buildTimeItem('Jam Datang', jamDatang, AppConstants.verifiedTeal),
                  ),
                  Container(width: 1, height: 48, color: Colors.grey.shade200),
                  Expanded(
                    child: _buildTimeItem('Jam Pulang', jamPulang, AppConstants.signalAmber),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // GPS
            if (lat != null && lon != null)
              _buildSection(
                title: 'Koordinat GPS',
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppConstants.inkNavy, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${(lat as num).toStringAsFixed(6)}, ${(lon as num).toStringAsFixed(6)}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppConstants.graphite,
                      ),
                    ),
                  ],
                ),
              ),

            if (lat != null) const SizedBox(height: 16),

            // Journal text
            if (teksJurnal != null && teksJurnal.isNotEmpty)
              _buildSection(
                title: 'Laporan Jurnal',
                child: Text(
                  teksJurnal,
                  style: const TextStyle(fontSize: 14, color: AppConstants.graphite, height: 1.6),
                ),
              ),

            if (teksJurnal != null) const SizedBox(height: 16),

            // Teacher note (if rejected)
            if (catatanGuru != null && catatanGuru.isNotEmpty)
              _buildSection(
                title: 'Catatan Guru',
                titleColor: AppConstants.rejectRust,
                child: Text(
                  catatanGuru,
                  style: const TextStyle(
                    color: AppConstants.rejectRust,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ),

            if (catatanGuru != null) const SizedBox(height: 16),

            // Photos
            if (fotoDatang != null || fotoJurnal != null)
              _buildSection(
                title: 'Dokumentasi',
                child: Column(
                  children: [
                    if (fotoDatang != null) _buildPhotoItem('Foto Absen Datang', fotoDatang),
                    if (fotoJurnal != null) ...[
                      if (fotoDatang != null) const SizedBox(height: 12),
                      _buildPhotoItem('Foto Bukti Aktivitas', fotoJurnal),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),

      // Fixed bottom action buttons
      bottomNavigationBar: isAlreadyValidated
          ? null
          : Container(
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
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: _isSubmitting
                  ? const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy))
                  : Row(
                      children: [
                        // Reject button
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppConstants.rejectRust,
                              side: const BorderSide(color: AppConstants.rejectRust),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded),
                            label: const Text('TOLAK', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => _showConfirmDialog('rejected'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Approve button
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.verifiedTeal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('SETUJUI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            onPressed: () => _showConfirmDialog('approved'),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }

  Widget _buildSection({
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
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: titleColor.withValues(alpha: 0.7),
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTimeItem(String label, String time, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildPhotoItem(String label, String path) {
    final fullUrl = path.startsWith('http')
        ? path
        : '${AppConstants.baseUrl.replaceAll('/api', '')}/$path';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            fullUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (e, err, s) => Container(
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
