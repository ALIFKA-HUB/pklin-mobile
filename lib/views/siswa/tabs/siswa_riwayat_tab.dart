import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants.dart';
import '../../../viewmodels/siswa_viewmodel.dart';
import '../revisi_jurnal_view.dart';
import '../detail_jurnal_view.dart';

class SiswaRiwayatTab extends StatefulWidget {
  const SiswaRiwayatTab({super.key});

  @override
  State<SiswaRiwayatTab> createState() => _SiswaRiwayatTabState();
}

class _SiswaRiwayatTabState extends State<SiswaRiwayatTab> {
  int _selectedMonth = DateTime.now().month;
  final int _selectedYear = DateTime.now().year;

  static const List<String> _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<SiswaViewModel>(
      builder: (context, vm, _) {
        // Filter riwayat by selected month+year
        final filtered = vm.riwayatData.where((item) {
          if (item['tanggal'] == null) return false;
          final date = DateTime.tryParse(item['tanggal']);
          if (date == null) return false;
          return date.month == _selectedMonth && date.year == _selectedYear;
        }).toList();

        return Scaffold(
          backgroundColor: AppConstants.paperMist,
          appBar: AppBar(
            title: const Text('Riwayat Absensi & Jurnal'),
            backgroundColor: AppConstants.inkNavy,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Month Filter
              _buildMonthFilter(),

              // List
              Expanded(
                child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy))
                    : filtered.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: () async => await vm.refresh(),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                return _buildRiwayatCard(context, filtered[index]);
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthFilter() {
    return Container(
      color: AppConstants.inkNavy,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(12, (index) {
            final month = index + 1;
            final isSelected = month == _selectedMonth;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedMonth = month),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _monthNames[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppConstants.inkNavy : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Tidak ada riwayat absensi\npada ${_monthNames[_selectedMonth - 1]} $_selectedYear.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayatCard(BuildContext context, Map<String, dynamic> item) {
    final tanggal = item['tanggal'] as String? ?? '-';
    final jamDatang = _formatTime(item['jam_datang']);
    final jamPulang = _formatTime(item['jam_pulang']);
    final teksJurnal = item['teks_jurnal'] as String?;
    final status = item['status_validasi'] as String? ?? 'pending';
    final statusKehadiran = item['status_kehadiran'] as String? ?? 'hadir';
    final catatanGuru = item['catatan_guru'] as String?;
    final keteranganIzin = item['keterangan_izin'] as String?;

    // Format date label
    String tanggalLabel = tanggal;
    final dateObj = DateTime.tryParse(tanggal);
    if (dateObj != null) {
      tanggalLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateObj);
    }

    final isIzinSakit = statusKehadiran == 'izin' || statusKehadiran == 'sakit';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailJurnalView(data: item)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: date + type & validation badges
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
                        _buildKehadiranBadge(statusKehadiran),
                        const SizedBox(width: 6),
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
                // Time row for normal presence
                Row(
                  children: [
                    const Icon(Icons.login_rounded, size: 16, color: AppConstants.verifiedTeal),
                    const SizedBox(width: 6),
                    Text(jamDatang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 16),
                    const Icon(Icons.logout_rounded, size: 16, color: AppConstants.signalAmber),
                    const SizedBox(width: 6),
                    Text(jamPulang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppConstants.graphite)),
                  ],
                ),

                // Journal preview
                if (teksJurnal != null && teksJurnal.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    teksJurnal,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.5),
                  ),
                ] else if (jamPulang == '--:--') ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Belum clock out / belum ada jurnal.',
                    style: TextStyle(fontSize: 12, color: AppConstants.signalAmber),
                  ),
                ],
              ],

              // Rejection alert & Revision Button
              if (status == 'rejected') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.rejectRust.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppConstants.rejectRust.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AppConstants.rejectRust, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            catatanGuru != null && catatanGuru.isNotEmpty ? 'Catatan: $catatanGuru' : 'Jurnal ini ditolak oleh guru.',
                            style: const TextStyle(
                              color: AppConstants.rejectRust,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => RevisiJurnalView(jurnalData: item)),
                            );
                            if (result == true && context.mounted) {
                              Provider.of<SiswaViewModel>(context, listen: false).refresh();
                            }
                          },
                          icon: const Icon(Icons.edit_note_rounded, size: 18),
                          label: const Text('Perbaiki / Revisi Jurnal'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.rejectRust,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKehadiranBadge(String jenis) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: jenis == 'sakit' ? AppConstants.rejectRust.withValues(alpha: 0.1) : AppConstants.signalAmber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: jenis == 'sakit' ? AppConstants.rejectRust.withValues(alpha: 0.4) : AppConstants.signalAmber.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        jenis.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: jenis == 'sakit' ? AppConstants.rejectRust : AppConstants.signalAmber,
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

  String _formatTime(dynamic rawTime) {
    if (rawTime == null) return '--:--';
    final dt = DateTime.tryParse(rawTime.toString());
    if (dt == null) return '--:--';
    return DateFormat('HH:mm').format(dt.toLocal());
  }
}
