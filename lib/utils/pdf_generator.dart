import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PdfGenerator {
  /// Generate and preview / print the official PKL Journal PDF document
  static Future<void> generateLaporanPdf({
    required Map<String, dynamic> profilData,
    required List<dynamic> riwayatData,
    String? bulan,
    String? tahun,
  }) async {
    final pdf = pw.Document();

    final nama = profilData['nama'] ?? '-';
    final nisn = profilData['nisn'] ?? '-';
    final kelas = profilData['kelas'] ?? '-';
    final jurusan = profilData['jurusan'] ?? '-';
    final industriNama = profilData['industri']?['nama'] ?? '-';
    final guruNama = profilData['guru_pembimbing']?['nama'] ?? '-';

    // Filter by month/year if provided
    final filtered = riwayatData.where((item) {
      if (bulan == null && tahun == null) return true;
      final tgl = item['tanggal'];
      if (tgl == null) return false;
      final dt = DateTime.tryParse(tgl.toString());
      if (dt == null) return false;
      if (bulan != null && dt.month.toString() != bulan) return false;
      if (tahun != null && dt.year.toString() != tahun) return false;
      return true;
    }).toList();

    // Sort ascending by date for report
    filtered.sort((a, b) {
      final da = DateTime.tryParse(a['tanggal']?.toString() ?? '') ?? DateTime(2000);
      final db = DateTime.tryParse(b['tanggal']?.toString() ?? '') ?? DateTime(2000);
      return da.compareTo(db);
    });

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header / KOP
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    'LAPORAN JURNAL KEGIATAN PRAKTIK KERJA LAPANGAN (PKL)',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'SISTEM MONITORING & PRESENSI TERPADU (PKLin)',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Divider(thickness: 1.5),
                ],
              ),
            ),
            pw.SizedBox(height: 12),

            // Biodata Siswa Section
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildMetaRow('Nama Siswa', nama),
                        pw.SizedBox(height: 4),
                        _buildMetaRow('NISN', nisn),
                        pw.SizedBox(height: 4),
                        _buildMetaRow('Kelas / Jurusan', '$kelas ($jurusan)'),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 16),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildMetaRow('Tempat PKL', industriNama),
                        pw.SizedBox(height: 4),
                        _buildMetaRow('Guru Pembimbing', guruNama),
                        pw.SizedBox(height: 4),
                        _buildMetaRow(
                          'Periode Cetak',
                          bulan != null && tahun != null ? 'Bulan $bulan / $tahun' : 'Semua Riwayat',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Tabel Logbook Harian
            pw.Text(
              'REKAPITULASI JURNAL & AKTIVITAS HARIAN',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headers: ['No', 'Hari / Tanggal', 'Waktu', 'Deskripsi Aktivitas / Keterangan', 'Status'],
              columnWidths: {
                0: const pw.FixedColumnWidth(24),
                1: const pw.FixedColumnWidth(85),
                2: const pw.FixedColumnWidth(65),
                3: const pw.FlexColumnWidth(3),
                4: const pw.FixedColumnWidth(60),
              },
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey900),
              headerAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              data: filtered.isEmpty
                  ? [
                      ['-', '-', '-', 'Tidak ada data aktivitas pada periode ini', '-']
                    ]
                  : List.generate(filtered.length, (i) {
                      final item = filtered[i];
                      final tglStr = item['tanggal'] ?? '-';
                      String formattedTgl = tglStr;
                      final dt = DateTime.tryParse(tglStr);
                      if (dt != null) {
                        formattedTgl = DateFormat('dd/MM/yyyy').format(dt);
                      }

                      final statusKehadiran = (item['status_kehadiran'] ?? 'hadir').toString().toUpperCase();
                      final isIzinSakit = statusKehadiran == 'IZIN' || statusKehadiran == 'SAKIT';

                      String waktu = '-';
                      if (!isIzinSakit) {
                        final datang = _formatJam(item['jam_datang']);
                        final pulang = _formatJam(item['jam_pulang']);
                        waktu = '$datang - $pulang';
                      } else {
                        waktu = statusKehadiran;
                      }

                      String aktivitas = '-';
                      if (isIzinSakit) {
                        aktivitas = '[$statusKehadiran] ${item['keterangan_izin'] ?? '-'}';
                      } else {
                        aktivitas = item['teks_jurnal'] ?? 'Belum mengisi jurnal.';
                      }

                      final statusVal = (item['status_validasi'] ?? 'pending').toString().toUpperCase();

                      return [
                        (i + 1).toString(),
                        formattedTgl,
                        waktu,
                        aktivitas,
                        statusVal,
                      ];
                    }),
            ),

            pw.SizedBox(height: 32),

            // Tanda Tangan Section
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text('Siswa Praktikan,', style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 48),
                    pw.Text(nama, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Text('NISN: $nisn', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text('Guru Pembimbing,', style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 48),
                    pw.Text(guruNama, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    pw.Text('NIP: -', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    // Open native printing / PDF preview
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_PKL_${nama.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildMetaRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 90,
          child: pw.Text(
            '$label:',
            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 8.5),
          ),
        ),
      ],
    );
  }

  static String _formatJam(dynamic raw) {
    if (raw == null) return '--:--';
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return '--:--';
    return DateFormat('HH:mm').format(dt.toLocal());
  }
}
