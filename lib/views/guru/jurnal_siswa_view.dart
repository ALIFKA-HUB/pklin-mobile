import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/guru_service.dart';
import '../../utils/constants.dart';
import 'detail_validasi_view.dart';

/// Shows all journal entries for a single supervised student.
class JurnalSiswaView extends StatefulWidget {
  final Map<String, dynamic> siswaData;

  const JurnalSiswaView({super.key, required this.siswaData});

  @override
  State<JurnalSiswaView> createState() => _JurnalSiswaViewState();
}

class _JurnalSiswaViewState extends State<JurnalSiswaView> {
  final GuruService _guruService = GuruService();

  bool _isLoading = true;
  String? _errorMessage;
  List<dynamic> _riwayat = [];

  @override
  void initState() {
    super.initState();
    _fetchRiwayat();
  }

  Future<void> _fetchRiwayat() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final siswaId = widget.siswaData['id'] as int;
    final result = await _guruService.getRiwayatSiswa(siswaId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          _riwayat = result['data'] as List<dynamic>;
        } else {
          _errorMessage = result['message'];
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.siswaData['nama'] ?? '-';
    final kelas = widget.siswaData['kelas'] ?? '-';

    return Scaffold(
      backgroundColor: AppConstants.paperMist,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(kelas, style: const TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: AppConstants.inkNavy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy))
          : _errorMessage != null
              ? _buildErrorState()
              : _riwayat.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _fetchRiwayat,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _riwayat.length,
                        itemBuilder: (context, index) =>
                            _buildJurnalCard(context, _riwayat[index]),
                      ),
                    ),
    );
  }

  Widget _buildJurnalCard(BuildContext context, Map<String, dynamic> item) {
    final tanggal = item['tanggal'] as String? ?? '-';
    final jamDatang = _formatTime(item['jam_datang']);
    final jamPulang = _formatTime(item['jam_pulang']);
    final teksJurnal = item['teks_jurnal'] as String?;
    final status = item['status_validasi'] as String? ?? 'pending';

    final statusKehadiran = item['status_kehadiran'] as String? ?? 'hadir';
    final keteranganIzin = item['keterangan_izin'] as String?;
    final isIzinSakit = statusKehadiran == 'izin' || statusKehadiran == 'sakit';

    String tanggalLabel = tanggal;
    final dateObj = DateTime.tryParse(tanggal);
    if (dateObj != null) {
      tanggalLabel = DateFormat('EEE, d MMM yyyy', 'id_ID').format(dateObj);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final refreshed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => DetailValidasiView(
                jurnalData: item,
                namaSiswa: widget.siswaData['nama'] ?? '-',
              ),
            ),
          );
          if (refreshed == true) _fetchRiwayat();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tanggalLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppConstants.inkNavy,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isIzinSakit) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: statusKehadiran == 'sakit'
                                ? AppConstants.rejectRust.withValues(alpha: 0.1)
                                : AppConstants.signalAmber.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: statusKehadiran == 'sakit'
                                  ? AppConstants.rejectRust.withValues(alpha: 0.4)
                                  : AppConstants.signalAmber.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            statusKehadiran.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: statusKehadiran == 'sakit'
                                  ? AppConstants.rejectRust
                                  : AppConstants.signalAmber,
                            ),
                          ),
                        ),
                      ],
                      _buildStatusBadge(status),
                    ],
                  ),
                ],
              ),
              const Divider(height: 16),
              if (isIzinSakit) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      statusKehadiran == 'sakit' ? Icons.local_hospital_rounded : Icons.event_note_rounded,
                      size: 18,
                      color: statusKehadiran == 'sakit' ? AppConstants.rejectRust : AppConstants.signalAmber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        keteranganIzin != null && keteranganIzin.isNotEmpty
                            ? keteranganIzin
                            : 'Pengajuan $statusKehadiran',
                        style: const TextStyle(fontSize: 13, color: AppConstants.graphite),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    const Icon(Icons.login_rounded, size: 15, color: AppConstants.verifiedTeal),
                    const SizedBox(width: 6),
                    Text(jamDatang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 16),
                    const Icon(Icons.logout_rounded, size: 15, color: AppConstants.signalAmber),
                    const SizedBox(width: 6),
                    Text(
                      jamPulang,
                      style: const TextStyle(fontSize: 13, color: AppConstants.graphite),
                    ),
                  ],
                ),
                if (teksJurnal != null && teksJurnal.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    teksJurnal,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.5),
                  ),
                ],
              ],
              if (status == 'pending') ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(Icons.touch_app_rounded, size: 14, color: AppConstants.signalAmber),
                    const SizedBox(width: 4),
                    Text(
                      'Ketuk untuk validasi',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppConstants.signalAmber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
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
        label = 'MENUNGGU';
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Belum ada jurnal absensi\nuntuk siswa ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: AppConstants.rejectRust),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppConstants.rejectRust),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchRiwayat,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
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
