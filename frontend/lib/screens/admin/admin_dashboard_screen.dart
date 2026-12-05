import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'admin_manage_reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const AdminDashboardScreen({Key? key, this.onNavigateTab}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchSummary();
    });
  }

  void _navigateToReports(BuildContext context, {required String tab, String category = 'Semua'}) {
    final adminProv = Provider.of<AdminProvider>(context, listen: false);
    adminProv.setSelectedTab(tab);
    adminProv.setSelectedCategory(category);
    adminProv.fetchReports();

    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(1);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminManageReportsScreen(initialTab: tab, initialCategory: category),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();
    final auth = context.watch<AuthProvider>();
    final summary = adminProv.summary;

    final total = summary?.totalLaporan ?? 34;
    final diproses = summary?.diproses ?? 8;
    final selesai = summary?.selesai ?? 21;
    final breakdown = summary?.breakdownKategori ?? {
      'Kursi': 12,
      'Proyektor': 7,
      'Lampu / AC': 6,
      'DLL': 9,
    };

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: Text(
          'Dashboard Admin',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.textPrimary),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: context.primaryCol),
            tooltip: 'Refresh Data',
            onPressed: () {
              adminProv.fetchSummary();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Logout',
            onPressed: () {
              auth.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await adminProv.fetchSummary();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Metrics Row (Slide 18 Mockup - Clickable Filter)
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      value: diproses.toString(),
                      label: 'Diproses',
                      bgColor: context.isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.35) : const Color(0xFFEFF6FF),
                      textColor: context.isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
                      borderColor: context.isDark ? const Color(0xFF3B82F6).withValues(alpha: 0.4) : const Color(0xFFBFDBFE),
                      onTap: () => _navigateToReports(context, tab: 'Diproses'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      value: selesai.toString(),
                      label: 'Selesai',
                      bgColor: context.isDark ? const Color(0xFF15803D).withValues(alpha: 0.28) : const Color(0xFFF0FDF4),
                      textColor: context.isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
                      borderColor: context.isDark ? const Color(0xFF22C55E).withValues(alpha: 0.4) : const Color(0xFFBBF7D0),
                      onTap: () => _navigateToReports(context, tab: 'Selesai'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      value: total.toString(),
                      label: 'Total',
                      bgColor: const Color(0xFF1E3A8A),
                      textColor: Colors.white,
                      borderColor: const Color(0xFF1E3A8A),
                      onTap: () => _navigateToReports(context, tab: 'Semua'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Breakdown Kategori Kerusakan (Slide 18 Mockup - Clickable Category Filter)
              Text(
                'Kategori Kerusakan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: context.surfaceBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: context.borderCol),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildCategoryRow(
                        'Kursi',
                        breakdown['Kursi'] ?? 12,
                        Icons.chair_outlined,
                        Colors.blue,
                        () => _navigateToReports(context, tab: 'Semua', category: 'Kursi'),
                      ),
                      const Divider(height: 18),
                      _buildCategoryRow(
                        'Proyektor',
                        breakdown['Proyektor'] ?? 7,
                        Icons.videocam_outlined,
                        Colors.purple,
                        () => _navigateToReports(context, tab: 'Semua', category: 'Proyektor'),
                      ),
                      const Divider(height: 18),
                      _buildCategoryRow(
                        'Lampu / AC',
                        breakdown['Lampu / AC'] ?? 6,
                        Icons.lightbulb_outline,
                        Colors.amber.shade800,
                        () => _navigateToReports(context, tab: 'Semua', category: 'Lampu / AC'),
                      ),
                      const Divider(height: 18),
                      _buildCategoryRow(
                        'DLL',
                        breakdown['DLL'] ?? 9,
                        Icons.category_outlined,
                        Colors.teal,
                        () => _navigateToReports(context, tab: 'Semua', category: 'DLL'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Action Cards (Slide 18 Mockup)
              _buildActionCard(
                title: 'Kelola Laporan',
                subtitle: 'Evaluasi, terima, atau tolak laporan civitas akademika',
                icon: Icons.assignment_outlined,
                color: const Color(0xFF1E3A8A),
                onTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(1);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminManageReportsScreen()),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                title: 'Rangkuman AI',
                subtitle: 'Ringkasan eksekutif dan tren kerusakan berbasis AI',
                icon: Icons.auto_awesome,
                color: const Color(0xFF7C3AED),
                onTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(2);
                  }
                },
              ),
              const SizedBox(height: 12),
              _buildActionCard(
                title: 'Prioritas Penanganan',
                subtitle: 'Scoring urgensi penanganan perbaikan fasilitas',
                icon: Icons.format_list_numbered_rounded,
                color: const Color(0xFFD97706),
                onTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(3);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String value,
    required String label,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
    VoidCallback? onTap,
  }) {
    return HoverTapBox(
      onTap: onTap,
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: borderColor),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 11,
                color: textColor.withValues(alpha: 0.7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String name, int count, IconData icon, Color color, VoidCallback? onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: context.hoverTint,
        splashColor: context.splashTint,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.subtleBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, size: 14, color: context.textSecondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return HoverTapBox(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: context.textSecondary),
        ],
      ),
    );
  }
}
