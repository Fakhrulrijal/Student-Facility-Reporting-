import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearCache(BuildContext context, SettingsProvider settings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(settings.tr('Bersihkan Cache Lokal?', 'Clear Local Cache?')),
        content: Text(
          settings.tr(
            'Cache gambar dan draf sementara yang menumpuk akan dihapus. Akun dan pengaturan IP server Anda tetap aman.',
            'Cached images and temporary drafts will be cleared. Your account and server IP settings remain safe.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(settings.tr('Batal', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
            child: Text(settings.tr('Bersihkan', 'Clear Now')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final cleared = await settings.clearLocalCache();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          settings.tr(
            'Penyimpanan lokal & cache berhasil dibersihkan ($cleared item sementara dihapus).',
            'Local cache cleared successfully ($cleared temporary items removed).',
          ),
        ),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          settings.tr('Pengaturan', 'Settings'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Tampilan / Tema
          _buildSectionTitle(settings.tr('Tampilan / Tema', 'Appearance / Theme')),
          Material(
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _buildThemeOption(
                  context: context,
                  settings: settings,
                  mode: ThemeMode.light,
                  icon: Icons.light_mode_outlined,
                  title: settings.tr('Mode Terang (Light)', 'Light Mode'),
                  subtitle: settings.tr('Tampilan cerah standar kampus', 'Bright campus standard look'),
                ),
                const Divider(height: 1, indent: 56),
                _buildThemeOption(
                  context: context,
                  settings: settings,
                  mode: ThemeMode.dark,
                  icon: Icons.dark_mode_outlined,
                  title: settings.tr('Mode Gelap (Dark)', 'Dark Mode'),
                  subtitle: settings.tr('Nyaman di mata saat malam hari', 'Easy on the eyes at night'),
                ),
                const Divider(height: 1, indent: 56),
                _buildThemeOption(
                  context: context,
                  settings: settings,
                  mode: ThemeMode.system,
                  icon: Icons.brightness_auto_outlined,
                  title: settings.tr('Ikuti Sistem', 'Follow System'),
                  subtitle: settings.tr('Otomatis menyesuaikan pengaturan HP', 'Matches device settings'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 2. Bahasa
          _buildSectionTitle(settings.tr('Bahasa Aplikasi', 'App Language')),
          Material(
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Text('🇮🇩', style: TextStyle(fontSize: 22)),
                  title: const Text('Bahasa Indonesia', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: !settings.isEnglish
                      ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                      : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                  onTap: () => settings.setLanguage('id'),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
                  title: const Text('English', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: settings.isEnglish
                      ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                      : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                  onTap: () => settings.setLanguage('en'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3. Notifikasi Laporan
          _buildSectionTitle(settings.tr('Notifikasi Laporan', 'Report Notifications')),
          Material(
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications_active_outlined, color: theme.colorScheme.primary),
                  title: Text(
                    settings.tr('Notifikasi Perubahan Status', 'Status Change Notifications'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: Text(
                    settings.tr(
                      'Aktifkan pemberitahuan saat status laporan berubah',
                      'Receive alerts when your report status updates',
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: settings.notificationsEnabled,
                  onChanged: (val) => settings.setNotificationsEnabled(val),
                ),
                if (settings.notificationsEnabled) ...[
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  CheckboxListTile(
                    title: Text(settings.tr('Menunggu Verifikasi (Diajukan)', 'Pending Verification'), style: const TextStyle(fontSize: 14)),
                    value: settings.notifyPending,
                    onChanged: (v) => settings.setStatusNotification(pending: v ?? true),
                  ),
                  CheckboxListTile(
                    title: Text(settings.tr('Sedang Diproses Teknisi', 'In Progress'), style: const TextStyle(fontSize: 14)),
                    value: settings.notifyProcess,
                    onChanged: (v) => settings.setStatusNotification(process: v ?? true),
                  ),
                  CheckboxListTile(
                    title: Text(settings.tr('Selesai Diperbaiki', 'Completed'), style: const TextStyle(fontSize: 14)),
                    value: settings.notifyDone,
                    onChanged: (v) => settings.setStatusNotification(done: v ?? true),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 4. Penyimpanan Lokal & Cache
          _buildSectionTitle(settings.tr('Penyimpanan Lokal', 'Local Storage')),
          Material(
            color: cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFD97706)),
              title: Text(
                settings.tr('Bersihkan Cache / Penyimpanan Lokal', 'Clear Cache / Local Storage'),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              subtitle: Text(
                settings.tr(
                  'Hapus data sementara & cache foto draf yang menumpuk',
                  'Remove temporary data and cached draft images',
                ),
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
              onTap: () => _confirmClearCache(context, settings),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF64748B)),
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required SettingsProvider settings,
    required ThemeMode mode,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = settings.themeMode == mode;
    final primary = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Icon(icon, color: selected ? primary : Colors.grey),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: selected
          ? Icon(Icons.check_circle, color: primary)
          : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      onTap: () => settings.setThemeMode(mode),
    );
  }
}
