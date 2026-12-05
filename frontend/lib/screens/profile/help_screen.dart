import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _copyContact(BuildContext context, SettingsProvider settings, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          settings.tr(
            '$label ($value) disalin ke clipboard.',
            '$label ($value) copied to clipboard.',
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E3A8A),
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
          settings.tr('Pusat Bantuan', 'Help Center'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Panduan Pelaporan (Cara Melapor)
          _sectionHeader(
            Icons.menu_book_outlined,
            settings.tr('Panduan Pelaporan (Cara Melapor)', 'Reporting Guide (How to Report)'),
            theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _stepItem(
                  '1',
                  settings.tr('Pilih Kategori & Lokasi Spesifik', 'Select Category & Specific Location'),
                  settings.tr(
                    'Gunakan fitur Scan QR pada fasilitas untuk pengisian otomatis, atau pilih kategori (Kursi, AC, Proyektor, dll) serta cantumkan gedung dan ruangan secara spesifik.',
                    'Scan the facility QR sticker to auto-fill details, or manually choose the category, building, and room number.',
                  ),
                ),
                const Divider(height: 20),
                _stepItem(
                  '2',
                  settings.tr('Lampirkan Foto Bukti Kerusakan', 'Attach Photo Proof of Damage'),
                  settings.tr(
                    'Ambil foto kondisi kerusakan dengan pencahayaan jelas, pilih tingkat keparahan (Ringan/Sedang/Berat), dan tuliskan deskripsi singkat.',
                    'Capture a clear photo of the damage, choose severity level (Minor/Moderate/Severe), and add a brief description.',
                  ),
                ),
                const Divider(height: 20),
                _stepItem(
                  '3',
                  settings.tr('Tinjau & Kirim Laporan', 'Review & Submit Report'),
                  settings.tr(
                    'Periksa kembali ringkasan laporan lalu klik Kirim. Anda langsung mendapat nomor tiket resmi (#TK-xxxx) untuk melacak proses perbaikan.',
                    'Review your report summary and submit to receive an official ticket ID (#TK-xxxx) for real-time tracking.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 2. Alur & Status Laporan
          _sectionHeader(
            Icons.timeline_rounded,
            settings.tr('Alur & Status Laporan', 'Report Flow & Status Guide'),
            theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _statusExplain(
                  settings.tr('Diajukan (Menunggu Verifikasi)', 'Submitted (Pending Verification)'),
                  const Color(0xFFD97706),
                  settings.tr(
                    'Laporan telah masuk ke sistem dan menunggu pemeriksaan kelayakan oleh Admin Sarpras.',
                    'Report received and waiting for review by Facility Admin.',
                  ),
                ),
                const SizedBox(height: 12),
                _statusExplain(
                  settings.tr('Diproses Teknisi', 'In Progress'),
                  const Color(0xFF2563EB),
                  settings.tr(
                    'Laporan disetujui! Teknisi kampus sedang dijadwalkan atau dalam pengerjaan perbaikan.',
                    'Approved! Campus technicians have been scheduled or are currently repairing it.',
                  ),
                ),
                const SizedBox(height: 12),
                _statusExplain(
                  settings.tr('Selesai', 'Completed'),
                  const Color(0xFF16A34A),
                  settings.tr(
                    'Fasilitas sudah selesai diperbaiki dan dapat digunakan kembali dengan normal.',
                    'Repair completed and the facility is ready for normal use.',
                  ),
                ),
                const SizedBox(height: 12),
                _statusExplain(
                  settings.tr('Ditolak', 'Rejected'),
                  const Color(0xFFDC2626),
                  settings.tr(
                    'Laporan duplikat atau data belum jelas (alasan penolakan tercantum di detail tiket).',
                    'Duplicate report or unclear evidence (rejection reason is shown on ticket detail).',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 3. FAQ (Pertanyaan yang Sering Diajukan)
          _sectionHeader(
            Icons.quiz_outlined,
            settings.tr('FAQ (Pertanyaan yang Sering Diajukan)', 'Frequently Asked Questions'),
            theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          _faqCard(
            cardBg,
            borderColor,
            settings.tr(
              'Bagaimana jika fasilitas rusak mendesak/berbahaya?',
              'What if a facility damage is urgent or hazardous?',
            ),
            settings.tr(
              'Pilih tingkat keparahan "Berat" saat melapor agar AI Prioritas otomatis menaikkan skor urgensi ke kategori Tinggi (penanganan darurat 1x24 jam). Jika menyangkut korsleting listrik atau bahaya fisik langsung, segera hubungi nomor WhatsApp/Ext Darurat Sarpras di bawah.',
              'Select "Severe" severity so the AI Priority Engine raises its urgency score to High (24-hour emergency SLA). For immediate electrical or safety hazards, contact Facility Helpdesk right away via the quick contact below.',
            ),
          ),
          const SizedBox(height: 8),
          _faqCard(
            cardBg,
            borderColor,
            settings.tr(
              'Apakah laporan saya bisa diedit atau dibatalkan?',
              'Can my submitted report be edited or cancelled?',
            ),
            settings.tr(
              'Laporan yang sudah dikirim menjadi arsip tiket resmi (#TK-xxxx) untuk menjaga keaslian jejak audit. Jika ada kesalahan informasi atau sudah terlanjur duplikat, silakan hubungi Admin Sarpras dengan menyertakan nomor tiket Anda.',
              'Submitted reports become official audit records (#TK-xxxx). If there is a mistake or duplicate report, please contact Facility Admin with your ticket number.',
            ),
          ),
          const SizedBox(height: 8),
          _faqCard(
            cardBg,
            borderColor,
            settings.tr(
              'Berapa lama proses penanganan laporan?',
              'How long does report handling take?',
            ),
            settings.tr(
              'Sesuai SLA kampus berbasis AI Scoring: Prioritas Tinggi (Skor > 80) ditangani dalam 1x24 jam, Prioritas Sedang (Skor 50–80) dalam 2–3 hari kerja, dan Prioritas Rendah (< 50) masuk jadwal pemeliharaan mingguan.',
              'Based on AI Priority SLA: High Priority (Score > 80) within 24 hours, Medium Priority (50–80) within 2–3 business days, and Low Priority (< 50) in the weekly maintenance cycle.',
            ),
          ),
          const SizedBox(height: 8),
          _faqCard(
            cardBg,
            borderColor,
            settings.tr(
              'Bagaimana jika stiker QR pada fasilitas hilang atau rusak?',
              'What if the facility QR sticker is missing or damaged?',
            ),
            settings.tr(
              'Anda tetap dapat melapor tanpa QR! Pilih opsi "Input Manual" pada halaman Lapor, lalu pilih Gedung, Ruangan, dan Kategori secara manual.',
              'You can still submit a report using "Manual Input" on the Report screen and selecting the Building, Room, and Category directly.',
            ),
          ),
          const SizedBox(height: 24),

          // 4. Kontak Admin / Bagian Sarana & Prasarana
          _sectionHeader(
            Icons.support_agent_outlined,
            settings.tr('Kontak Admin / Bagian Sarana & Prasarana', 'Facility & Infrastructure Helpdesk'),
            theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDCFCE7),
                    child: Icon(Icons.chat_outlined, color: Color(0xFF16A34A)),
                  ),
                  title: const Text('WhatsApp Sarpras Kampus', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: const Text('+62 812-9876-5432 · Jam Kerja 08.00–16.00'),
                  trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  onTap: () => _copyContact(context, settings, 'WhatsApp Sarpras', '+62 812-9876-5432'),
                ),
                const Divider(height: 1, indent: 64),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.email_outlined, color: Color(0xFF2563EB)),
                  ),
                  title: const Text('Email Helpdesk Fasilitas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: const Text('sarpras@kampus.ac.id'),
                  trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  onTap: () => _copyContact(context, settings, 'Email Sarpras', 'sarpras@kampus.ac.id'),
                ),
                const Divider(height: 1, indent: 64),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Icon(Icons.phone_in_talk_outlined, color: Color(0xFFD97706)),
                  ),
                  title: Text(settings.tr('Ekstensi Kantor Bagian Umum', 'Campus Office Extension'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: const Text('Ext. 104 · Gedung Rektorat Lt. 1'),
                  trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  onTap: () => _copyContact(context, settings, 'Ekstensi Kantor', 'Ext. 104'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 5. Versi Aplikasi di bagian bawah
          Center(
            child: Column(
              children: [
                Text(
                  'Student Facility Reporting',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(
                  settings.tr('Versi Aplikasi 1.0.0 (Build 1)', 'App Version 1.0.0 (Build 1)'),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _stepItem(String num, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: const Color(0xFF1E3A8A),
          child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 3),
              Text(desc, style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF64748B))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusExplain(String label, Color color, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 3),
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: color)),
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(fontSize: 12.5, height: 1.35, color: Color(0xFF64748B))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _faqCard(Color bg, Color border, String question, String answer) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: ExpansionTile(
        shape: const Border(),
        title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(answer, style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
