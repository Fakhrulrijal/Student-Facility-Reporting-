import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/status_badge.dart';
import '../report/create_report_screen.dart';
import 'report_detail_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({Key? key}) : super(key: key);

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final List<String> _tabs = ['Semua', 'Diproses', 'Selesai'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports();
    });
  }

  void _loadReports() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userId = auth.user?.idUser ?? auth.user?.nomorInduk ?? 'USR-001';
    Provider.of<ReportProvider>(context, listen: false).fetchUserReports(userId);
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return '29 Oktober 2026';
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportProv = context.watch<ReportProvider>();
    final settings = context.watch<SettingsProvider>();
    final filteredList = reportProv.filteredUserReports;

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: Text(
          settings.tr('Laporan Saya', 'My Reports'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.textPrimary),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Segmented Tab Bar (Slide 14)
          Container(
            color: context.surfaceBg,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.subtleBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: _tabs.map((tab) {
                  final isSelected = reportProv.selectedTab == tab;
                  return Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        hoverColor: context.hoverTint,
                        onTap: () {
                          reportProv.setSelectedTab(tab);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? context.surfaceBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              tab,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? context.primaryCol : context.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Divider(height: 1, color: context.borderCol),

          // Konten List Laporan / Empty State
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _loadReports();
              },
              child: reportProv.isLoadingUserReports
                  ? const Center(child: CircularProgressIndicator())
                  : filteredList.isEmpty
                      // Empty State UI (Slide 15 Mockup)
                      ? Center(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: context.softPrimaryBg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.help_outline_rounded,
                                    size: 44,
                                    color: context.primaryCol,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Belum Ada Laporan',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Laporan yang kamu buat dengan status "${reportProv.selectedTab}" akan tampil di sini.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: context.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  height: 44,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const CreateReportScreen()),
                                      );
                                    },
                                    icon: const Icon(Icons.add, size: 18),
                                    label: const Text('Buat Laporan', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1E3A8A),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      // Daftar Laporan (Slide 14 Mockup)
                      : ListView.separated(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (ctx, index) {
                            final item = filteredList[index];
                            return HoverTapBox(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReportDetailScreen(report: item),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Thumbnail Foto
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: context.subtleBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.photo_outlined,
                                      color: context.primaryCol,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Rincian Fasilitas & Ruangan
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.kategori} - ${item.lokasi}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatDate(item.createdAt),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.nomorTiket,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: context.primaryCol,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Badge Status (Slide 14)
                                  StatusBadge(status: item.status),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
