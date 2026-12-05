import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/report_model.dart';
import 'admin_action_plan_screen.dart';
import 'admin_reject_report_screen.dart';

class AdminReportDetailScreen extends StatelessWidget {
  final ReportModel report;

  const AdminReportDetailScreen({Key? key, required this.report}) : super(key: key);

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return '29 Okt 2026';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pelapor = report.namaPelapor ?? 'Andrean';
    final nim = report.nomorIndukPelapor ?? '12345678';

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: Text(
          'Detail Laporan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.textPrimary),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Foto Bukti Kerusakan Banner (Slide 20 Mockup)
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: context.subtleBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.borderCol),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library_outlined, size: 48, color: context.textSecondary),
                    const SizedBox(height: 8),
                    Text(
                      'Foto Kerusakan: ${report.kategori}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: context.textPrimary),
                    ),
                    Text(
                      report.nomorTiket,
                      style: TextStyle(fontSize: 12, color: context.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Judul & Pelapor (Slide 20 Mockup)
            Text(
              '${report.kategori} rusak – ${report.lokasi}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pelapor: $pelapor ($nim) · ${_formatDate(report.createdAt)}',
              style: TextStyle(
                fontSize: 13,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Card Data Laporan (Slide 20 Mockup)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surfaceBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.borderCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DATA LAPORAN',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('Kategori:', style: TextStyle(color: context.textSecondary, fontSize: 13)),
                      const SizedBox(width: 8),
                      Text(
                        report.kategori,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: context.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Lokasi:', style: TextStyle(color: context.textSecondary, fontSize: 13)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          report.lokasi,
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: context.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Keparahan:', style: TextStyle(color: context.textSecondary, fontSize: 13)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.isDark ? const Color(0xFFB45309).withValues(alpha: 0.3) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          report.tingkatKeparahan,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: context.isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(Dipilih oleh pelapor)',
                        style: TextStyle(fontSize: 11, color: context.textSecondary),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text('Deskripsi:', style: TextStyle(color: context.textSecondary, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    report.deskripsi,
                    style: TextStyle(fontSize: 14, color: context.textPrimary, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Box Evaluasi Tiket Admin (Slide 20 Mockup: "Laporan layak diproses?")
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.softPrimaryBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.primaryCol.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    'Laporan layak diproses?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.primaryCol,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Tombol Tolak (Slide 20 Mockup)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminRejectReportScreen(report: report),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(color: Colors.red.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Tolak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Tombol Terima (Slide 20 Mockup)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminActionPlanScreen(report: report),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Terima', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
