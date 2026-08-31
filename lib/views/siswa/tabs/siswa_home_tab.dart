import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utils/constants.dart';
import '../../../viewmodels/siswa_viewmodel.dart';
import '../clock_in_view.dart';
import '../clock_out_view.dart';
import '../ajukan_izin_view.dart';
import 'package:intl/intl.dart';

class SiswaHomeTab extends StatelessWidget {
  const SiswaHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SiswaViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading && vm.profilData == null) {
          return const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy));
        }

        final nama = vm.profilData?['nama'] ?? 'Siswa';
        final firstName = nama.split(' ')[0];
        final kelas = vm.profilData?['kelas'] ?? '-';
        
        // Extract status today
        final absenHariIni = vm.absenHariIni;
        final isIzin = absenHariIni != null &&
            (absenHariIni['status_kehadiran'] == 'izin' || absenHariIni['status_kehadiran'] == 'sakit');
        final sudahDatang = absenHariIni != null && absenHariIni['jam_datang'] != null;
        final sudahPulang = absenHariIni != null && absenHariIni['jam_pulang'] != null;

        return RefreshIndicator(
          onRefresh: () async => await vm.refresh(),
          child: CustomScrollView(
            slivers: [
              // Header Sliver
              SliverAppBar(
                backgroundColor: AppConstants.inkNavy,
                expandedHeight: 160.0,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $firstName!',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        'Kelas $kelas',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Body Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Status Kehadiran Hari Ini
                      const Text(
                        'Status Kehadiran Hari Ini',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.inkNavy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildStatusCard(context, absenHariIni),

                      const SizedBox(height: 32),

                      // Tombol Aksi Utama (Clock In / Clock Out / Izin)
                      if (isIzin)
                        _buildIzinState(context, absenHariIni!)
                      else if (!sudahDatang) ...[
                        _buildActionCard(
                          context,
                          title: 'Clock In (Absen Datang)',
                          subtitle: 'Catat waktu kedatangan Anda di industri',
                          icon: Icons.camera_alt_rounded,
                          color: AppConstants.signalAmber,
                          onTap: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => const ClockInView()),
                            );
                            if (result == true && context.mounted) {
                              Provider.of<SiswaViewModel>(context, listen: false).refresh();
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => const AjukanIzinView()),
                            );
                            if (result == true && context.mounted) {
                              Provider.of<SiswaViewModel>(context, listen: false).refresh();
                            }
                          },
                          icon: const Icon(Icons.event_busy_rounded, color: AppConstants.graphite, size: 20),
                          label: const Text(
                            'Tidak Masuk? Ajukan Izin / Sakit',
                            style: TextStyle(color: AppConstants.graphite, fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ] else if (sudahDatang && !sudahPulang)
                        _buildActionCard(
                          context,
                          title: 'Clock Out (Isi Jurnal)',
                          subtitle: 'Catat waktu pulang dan laporan harian',
                          icon: Icons.edit_document,
                          color: AppConstants.verifiedTeal,
                          onTap: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(builder: (_) => const ClockOutView()),
                            );
                            if (result == true && context.mounted) {
                              Provider.of<SiswaViewModel>(context, listen: false).refresh();
                            }
                          },
                        )
                      else
                        _buildSuccessState(context),

                      const SizedBox(height: 32),

                      // Ringkasan Bulan Ini
                      const Text(
                        'Ringkasan Bulan Ini',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.inkNavy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem('Hadir', vm.totalHadir, AppConstants.inkNavy),
                          ),
                          Expanded(
                            child: _buildStatItem('Izin/Sakit', vm.totalIzin + vm.totalSakit, AppConstants.signalAmber),
                          ),
                          Expanded(
                            child: _buildStatItem('Disetujui', vm.totalDisetujui, AppConstants.verifiedTeal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(BuildContext context, Map<String, dynamic>? absen) {
    if (absen == null) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        color: Colors.white,
        child: const Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, size: 48, color: AppConstants.signalAmber),
              SizedBox(height: 12),
              Text(
                'Anda belum absen hari ini',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppConstants.graphite),
              ),
            ],
          ),
        ),
      );
    }

    final isIzin = absen['status_kehadiran'] == 'izin' || absen['status_kehadiran'] == 'sakit';
    if (isIzin) {
      final jenis = (absen['status_kehadiran'] as String).toUpperCase();
      final statusVal = absen['status_validasi'] == 'approved'
          ? 'Disetujui'
          : (absen['status_validasi'] == 'rejected' ? 'Ditolak' : 'Menunggu Validasi');
      final valColor = absen['status_validasi'] == 'approved'
          ? AppConstants.verifiedTeal
          : (absen['status_validasi'] == 'rejected' ? AppConstants.rejectRust : AppConstants.signalAmber);

      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: valColor.withValues(alpha: 0.15),
                radius: 24,
                child: Icon(
                  absen['status_kehadiran'] == 'sakit' ? Icons.local_hospital_rounded : Icons.event_note_rounded,
                  color: valColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengajuan $jenis',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppConstants.inkNavy),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: $statusVal',
                      style: TextStyle(fontSize: 13, color: valColor, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final formatTime = DateFormat('HH:mm');
    final jamDatang = absen['jam_datang'] != null ? formatTime.format(DateTime.parse(absen['jam_datang']).toLocal()) : '--:--';
    final jamPulang = absen['jam_pulang'] != null ? formatTime.format(DateTime.parse(absen['jam_pulang']).toLocal()) : '--:--';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTimeColumn('Jam Datang', jamDatang, AppConstants.inkNavy),
            Container(width: 1, height: 40, color: Colors.grey.shade300),
            _buildTimeColumn('Jam Pulang', jamPulang, AppConstants.inkNavy),
          ],
        ),
      ),
    );
  }

  Widget _buildIzinState(BuildContext context, Map<String, dynamic> absen) {
    final jenis = (absen['status_kehadiran'] as String? ?? 'IZIN').toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.signalAmber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.signalAmber.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppConstants.signalAmber, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengajuan $jenis Terkirim',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
                ),
                const SizedBox(height: 4),
                Text(
                  absen['keterangan_izin'] != null && absen['keterangan_izin'].toString().isNotEmpty
                      ? absen['keterangan_izin'].toString()
                      : 'Menunggu konfirmasi dan validasi dari guru pembimbing.',
                  style: const TextStyle(fontSize: 12, color: AppConstants.graphite),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeColumn(String label, String time, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.verifiedTeal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.verifiedTeal.withValues(alpha: 0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: AppConstants.verifiedTeal, size: 36),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selesai untuk Hari Ini!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.verifiedTeal),
                ),
                SizedBox(height: 4),
                Text(
                  'Anda telah melengkapi absensi dan jurnal harian.',
                  style: TextStyle(fontSize: 12, color: AppConstants.graphite),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
