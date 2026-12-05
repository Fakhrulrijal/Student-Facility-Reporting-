import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/status_badge.dart';
import 'admin_report_detail_screen.dart';

class AdminManageReportsScreen extends StatefulWidget {
  final String? initialTab;
  final String? initialCategory;

  const AdminManageReportsScreen({Key? key, this.initialTab, this.initialCategory}) : super(key: key);

  @override
  State<AdminManageReportsScreen> createState() => _AdminManageReportsScreenState();
}

class _AdminManageReportsScreenState extends State<AdminManageReportsScreen> {
  final List<String> _tabs = ['Semua', 'Diajukan', 'Diproses', 'Selesai'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<AdminProvider>(context, listen: false);
      if (widget.initialTab != null) {
        prov.setSelectedTab(widget.initialTab!);
      }
      if (widget.initialCategory != null) {
        prov.setSelectedCategory(widget.initialCategory!);
      }
      prov.fetchReports();
    });
  }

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
    final adminProv = context.watch<AdminProvider>();
    final reports = adminProv.filteredReports;
    final total = adminProv.totalLaporan;
    final menunggu = adminProv.menungguPeninjauan;

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: Text(
          'Kelola Laporan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.textPrimary),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: context.primaryCol),
            onPressed: () => adminProv.fetchReports(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Segmented Tab Bar (Slide 19 Mockup)
          Container(
            color: context.surfaceBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 42,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.subtleBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: _tabs.map((tab) {
                  final isSelected = adminProv.selectedTab == tab;
                  return Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        hoverColor: context.hoverTint,
                        onTap: () {
                          adminProv.setSelectedTab(tab);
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

          // Subheader Banner Laporan (Slide 19 Mockup: "34 laporan · 5 menunggu peninjauan")
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: context.subtleBg,
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: context.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '$total laporan · $menunggu menunggu peninjauan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // Active Category Filter Chip (Jika difilter dari Kategori Dashboard)
          if (adminProv.selectedCategory != 'Semua')
            Container(
              color: context.surfaceBg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.softPrimaryBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.primaryCol.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Kategori: ${adminProv.selectedCategory}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: context.primaryCol,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => adminProv.clearCategoryFilter(),
                          child: Icon(Icons.close, size: 14, color: context.primaryCol),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => adminProv.clearCategoryFilter(),
                    child: const Text(
                      'Hapus Filter Kategori',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 1, color: context.borderCol),

          // List Laporan Aktif
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await adminProv.fetchReports();
              },
              child: adminProv.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : reports.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'Tidak ada laporan dengan status "${adminProv.selectedTab}".',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: reports.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (ctx, index) {
                            final item = reports[index];
                            final pelapor = item.namaPelapor ?? 'Pelapor';

                            return HoverTapBox(
                              onTap: () {
                                adminProv.selectReportForAction(item);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminReportDetailScreen(report: item),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Thumbnail
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: context.subtleBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.photo_outlined, color: context.primaryCol, size: 24),
                                  ),
                                  const SizedBox(width: 14),

                                  // Detail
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
                                        const SizedBox(height: 3),
                                        Text(
                                          '$pelapor · ${_formatDate(item.createdAt)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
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

                                  // Badge Status (Slide 19)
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
