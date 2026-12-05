import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/report_photo_viewer.dart';
import '../../widgets/user_avatar.dart';
import '../auth/login_screen.dart';
import '../report/create_report_screen.dart';
import '../tracking/my_reports_screen.dart';
import '../tracking/report_detail_screen.dart';
import '../../models/report_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final reportProv = context.watch<ReportProvider>();
    final settings = context.watch<SettingsProvider>();
    final userName = auth.user?.nama ?? 'Andrean';

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        elevation: 0,
        title: Row(
          children: [
            UserAvatar(
              fotoProfil: auth.user?.fotoProfil ?? '',
              radius: 20,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hallo $userName',
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  auth.user?.nomorInduk ?? '12345678',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: settings.tr('Logout', 'Sign Out'),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              settings.tr('Apa yang ingin kamu laporkan?', 'What would you like to report?'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Card 1: Buat Laporan (Slide 6)
            HoverTapBox(
              onTap: () {
                reportProv.resetForm();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateReportScreen()),
                );
              },
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.all(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.tr('Buat Laporan', 'Create Report'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          settings.tr('Foto kerusakan atau scan QR fasilitas', 'Capture damage photo or scan facility QR'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2: Laporan Saya (Slide 6 & Slide 14)
            HoverTapBox(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyReportsScreen()),
                );
              },
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.softPrimaryBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.assignment_outlined, color: context.primaryCol),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.tr('Laporan Saya', 'My Reports'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          settings.tr('Pantau status tiket laporanmu', 'Track your report ticket status'),
                          style: TextStyle(fontSize: 12, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 16, color: context.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Laporan Terakhir Section (Slide 6)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  settings.tr('Laporan Terakhir', 'Recent Report'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MyReportsScreen()),
                    );
                  },
                  child: Text(settings.tr('Lihat Semua', 'See All')),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Latest Ticket Card
            HoverTapBox(
              onTap: () {
                final report = reportProv.lastSubmittedReport ?? ReportModel(
                  idLaporan: 'LAP-SAMPLE-01',
                  nomorTiket: '#TK-0012',
                  lokasi: 'Ruang A002 – Gedung A',
                  kategori: 'Kursi',
                  tingkatKeparahan: 'Sedang',
                  deskripsi: 'Sandaran kursi patah saat dipakai, berbahaya untuk mahasiswa.',
                  fotoUrl: '/uploads/sample.jpg',
                  status: 'Diajukan',
                  createdAt: '2026-10-29T10:15:00Z',
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReportDetailScreen(report: report)),
                );
              },
              borderRadius: BorderRadius.circular(12),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  reportProv.lastSubmittedReport != null
                      ? ReportPhotoThumbnail(
                          fotoUrl: reportProv.lastSubmittedReport!.fotoUrl,
                          size: 54,
                          fallbackIcon: Icons.chair_outlined,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 54,
                            height: 54,
                            color: context.softPrimaryBg,
                            child: Icon(Icons.chair_outlined, color: context.primaryCol),
                          ),
                        ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reportProv.lastSubmittedReport?.nomorTiket ?? '#TK-0012',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: context.primaryCol,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reportProv.lastSubmittedReport != null
                              ? '${reportProv.lastSubmittedReport!.kategori} - ${reportProv.lastSubmittedReport!.lokasi}'
                              : 'Kursi - Ruang A002',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Diajukan pada 29 Oktober 2026',
                          style: TextStyle(fontSize: 12, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.isDark ? const Color(0xFFB45309).withValues(alpha: 0.3) : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Diajukan',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
