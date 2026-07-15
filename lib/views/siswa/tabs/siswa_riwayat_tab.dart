import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants.dart';
import '../../../viewmodels/siswa_viewmodel.dart';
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
            title: const Text('Riwayat Absensi'),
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

    // Format date label
    String tanggalLabel = tanggal;
    final dateObj = DateTime.tryParse(tanggal);
    if (dateObj != null) {
      tanggalLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateObj);
    }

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
              // Header row: date + status badge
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
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  _buildStatusBadge(status),
                ],
              ),
              const Divider(height: 16),

              // Time row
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
                const SizedBox(height: 4),
                const Text(
                  'Lihat selengkapnya...',
                  style: TextStyle(fontSize: 11, color: AppConstants.inkNavy, fontWeight: FontWeight.w600),
                ),
              ] else if (jamPulang == '--:--') ...[
                const SizedBox(height: 8),
                const Text(
                  'Belum clock out / belum ada jurnal.',
                  style: TextStyle(fontSize: 12, color: AppConstants.signalAmber),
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

  String _formatTime(dynamic rawTime) {
    if (rawTime == null) return '--:--';
    final dt = DateTime.tryParse(rawTime.toString());
    if (dt == null) return '--:--';
    return DateFormat('HH:mm').format(dt.toLocal());
  }
}
