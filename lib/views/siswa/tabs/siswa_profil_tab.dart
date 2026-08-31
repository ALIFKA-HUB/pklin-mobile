import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../utils/constants.dart';
import '../../../utils/pdf_generator.dart';
import '../../../viewmodels/siswa_viewmodel.dart';

class SiswaProfilTab extends StatelessWidget {
  const SiswaProfilTab({super.key});

  Future<void> _launchWhatsApp(BuildContext context, String? phone) async {
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp guru tidak tersedia.')),
      );
      return;
    }

    // Format phone number: remove non-numeric chars, ensure it starts with country code (e.g. 62)
    String cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final url = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka WhatsApp.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SiswaViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading && vm.profilData == null) {
          return const Center(child: CircularProgressIndicator(color: AppConstants.inkNavy));
        }

        final profil = vm.profilData;
        if (profil == null) {
          return const Center(child: Text('Data profil tidak ditemukan.'));
        }

        final industri = profil['industri'];
        final guru = profil['guru_pembimbing'];

        return Scaffold(
          backgroundColor: AppConstants.paperMist,
          appBar: AppBar(
            title: const Text('Profil Saya'),
            backgroundColor: AppConstants.inkNavy,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: RefreshIndicator(
            onRefresh: () async => await vm.refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Card Profil Pribadi ---
                  _buildSectionTitle('Data Pribadi'),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 40,
                            backgroundColor: AppConstants.inkNavy,
                            child: Icon(Icons.person_rounded, size: 40, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            profil['nama'] ?? '-',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profil['nisn'] ?? '-',
                            style: const TextStyle(fontSize: 14, fontFamily: 'monospace', color: AppConstants.graphite),
                          ),
                          const Divider(height: 32),
                          _buildInfoRow('Kelas', profil['kelas'] ?? '-'),
                          const SizedBox(height: 12),
                          _buildInfoRow('Jurusan', profil['jurusan'] ?? '-'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- Card Data Industri ---
                  _buildSectionTitle('Penempatan PKL'),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: industri == null
                          ? const Center(
                              child: Text(
                                'Belum di-plot ke industri mana pun.',
                                style: TextStyle(color: AppConstants.signalAmber, fontWeight: FontWeight.w600),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.business_rounded, color: AppConstants.inkNavy),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        industri['nama'] ?? '-',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildInfoRow('Alamat', industri['alamat'] ?? '-'),
                                const SizedBox(height: 12),
                                _buildInfoRow('Radius Presensi', '${industri['radius']} meter'),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- Card Guru Pembimbing ---
                  _buildSectionTitle('Guru Pembimbing'),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: guru == null
                          ? const Center(
                              child: Text(
                                'Belum memiliki guru pembimbing.',
                                style: TextStyle(color: AppConstants.signalAmber, fontWeight: FontWeight.w600),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      backgroundColor: AppConstants.paperMist,
                                      child: Icon(Icons.supervised_user_circle_rounded, color: AppConstants.inkNavy),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            guru['nama'] ?? '-',
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            guru['no_whatsapp'] ?? '-',
                                            style: const TextStyle(fontSize: 12, color: AppConstants.graphite),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppConstants.verifiedTeal,
                                      side: const BorderSide(color: AppConstants.verifiedTeal),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                                    label: const Text('Hubungi via WhatsApp'),
                                    onPressed: () => _launchWhatsApp(context, guru['no_whatsapp']),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- Card Cetak Laporan PDF ---
                  _buildSectionTitle('Laporan & Berkas PKL'),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.picture_as_pdf_rounded, color: AppConstants.rejectRust, size: 24),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Cetak Buku Jurnal PKL (PDF)',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.inkNavy),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Unduh dan cetak seluruh rekapitulasi kehadiran dan jurnal kegiatan harian magang dalam format dokumen resmi sekolah.',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.inkNavy,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.print_rounded, size: 18),
                              label: const Text('GENERATE & CETAK PDF', style: TextStyle(fontWeight: FontWeight.bold)),
                              onPressed: () async {
                                await PdfGenerator.generateLaporanPdf(
                                  profilData: profil,
                                  riwayatData: vm.riwayatData,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppConstants.inkNavy,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ),
        const Text(': ', style: TextStyle(color: Colors.grey)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppConstants.inkNavy),
          ),
        ),
      ],
    );
  }
}
