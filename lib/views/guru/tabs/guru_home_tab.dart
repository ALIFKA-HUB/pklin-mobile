import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utils/constants.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/guru_viewmodel.dart';
import '../jurnal_siswa_view.dart';

class GuruHomeTab extends StatelessWidget {
  const GuruHomeTab({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    return 'Selamat Sore';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GuruViewModel, AuthViewModel>(
      builder: (context, guruVM, authVM, _) {
        final namaGuru = authVM.currentUser?.nama ?? 'Guru';
        final firstName = namaGuru.split(' ')[0];
        final greeting = _getGreeting();

        // Count pending across all students
        int totalPending = 0;

        if (guruVM.isLoading && guruVM.siswaBimbingan.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy));
        }

        return RefreshIndicator(
          onRefresh: () async => await guruVM.refresh(),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                backgroundColor: AppConstants.inkNavy,
                expandedHeight: 160,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting,',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        firstName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Stat Cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Siswa Bimbingan',
                              guruVM.siswaBimbingan.length.toString(),
                              Icons.people_rounded,
                              AppConstants.inkNavy,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              'Menunggu Validasi',
                              guruVM.totalPending.toString(),
                              Icons.pending_actions_rounded,
                              AppConstants.signalAmber,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Student List
                      const Text(
                        'Daftar Siswa Bimbingan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.inkNavy,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (guruVM.errorMessage != null)
                        _buildErrorState(guruVM.errorMessage!)
                      else if (guruVM.siswaBimbingan.isEmpty)
                        _buildEmptyState()
                      else
                        ...guruVM.siswaBimbingan.map(
                          (siswa) => _buildSiswaCard(context, siswa),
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

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildSiswaCard(BuildContext context, Map<String, dynamic> siswa) {
    final industri = siswa['industri'];
    final pendingCount = (siswa['pending_count'] as num? ?? 0).toInt();

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => JurnalSiswaView(siswaData: siswa),
            ),
          );
          if (context.mounted) {
            Provider.of<GuruViewModel>(context, listen: false).refresh();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppConstants.inkNavy.withValues(alpha: 0.1),
                child: Text(
                  (siswa['nama'] as String).isNotEmpty
                      ? (siswa['nama'] as String)[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.inkNavy,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      siswa['nama'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppConstants.inkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      siswa['kelas'] ?? '-',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    if (industri != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.business_rounded, size: 12, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              industri['nama'] ?? '-',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (pendingCount > 0)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppConstants.signalAmber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$pendingCount Menunggu',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.signalAmber,
                    ),
                  ),
                ),
              const Icon(Icons.chevron_right_rounded, color: AppConstants.graphite),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(Icons.people_outline_rounded, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'Belum ada siswa bimbingan.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.rejectRust.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.rejectRust.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppConstants.rejectRust),
          const SizedBox(width: 12),
          Expanded(child: Text(msg, style: const TextStyle(color: AppConstants.rejectRust))),
        ],
      ),
    );
  }
}
