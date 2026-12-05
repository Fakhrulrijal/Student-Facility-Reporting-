import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _namaController;
  late final TextEditingController _teleponController;

  Uint8List? _selectedAvatarBytes;
  String? _selectedAvatarName;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _namaController = TextEditingController(text: user?.nama ?? '');
    _teleponController = TextEditingController(text: user?.telepon ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 800,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedAvatarBytes = bytes;
        _selectedAvatarName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAvatarOptions(SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: Color(0xFF1E3A8A)),
                title: Text(settings.tr('Ambil Foto dari Kamera', 'Take Photo from Camera')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatar(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF1E3A8A)),
                title: Text(settings.tr('Pilih dari Galeri', 'Choose from Gallery')),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatar(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final settings = context.read<SettingsProvider>();

    final success = await auth.updateProfile(
      nama: _namaController.text.trim(),
      telepon: _teleponController.text.trim(),
      avatarBytes: _selectedAvatarBytes,
      avatarFilename: _selectedAvatarName,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  settings.tr(
                    'Perubahan profil berhasil disimpan ke database.',
                    'Profile changes saved successfully.',
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Gagal menyimpan perubahan.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.user;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          settings.tr('Edit Profil', 'Edit Profile'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Foto Profil / Avatar Picker
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => _showAvatarOptions(settings),
                      child: UserAvatar(
                        fotoProfil: user?.fotoProfil ?? '',
                        previewBytes: _selectedAvatarBytes,
                        radius: 52,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Material(
                        color: theme.colorScheme.primary,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _showAvatarOptions(settings),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _showAvatarOptions(settings),
                  child: Text(
                    settings.tr('Unggah / Ganti Foto Profil', 'Upload / Change Profile Photo'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Nama Lengkap (Editable)
              Text(
                settings.tr('Nama Lengkap', 'Full Name'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  hintText: settings.tr('Masukkan nama lengkap Anda', 'Enter your full name'),
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 2) {
                    return settings.tr(
                      'Nama lengkap minimal 2 karakter.',
                      'Full name must be at least 2 characters.',
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Nomor WhatsApp / Telepon Aktif (Editable)
              Text(
                settings.tr('Nomor WhatsApp / Telepon Aktif', 'Active WhatsApp / Phone Number'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '0812xxxxxxxx',
                  prefixIcon: const Icon(Icons.phone_android_outlined),
                  helperText: settings.tr(
                    'Digunakan petugas sarana prasarana jika perlu konfirmasi lokasi atau kondisi kerusakan.',
                    'Used by facility technicians to confirm damage location or condition.',
                  ),
                  helperMaxLines: 2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (val) {
                  final cleaned = val?.trim() ?? '';
                  if (cleaned.isNotEmpty && !RegExp(r'^[0-9+\-\s]{8,20}$').hasMatch(cleaned)) {
                    return settings.tr(
                      'Masukkan nomor telepon yang valid (8–20 digit).',
                      'Please enter a valid phone number (8–20 digits).',
                    );
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),

              // Email Kampus / Akun (Informasi / Kontak Pemulihan)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.verified_user_outlined, size: 18, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          settings.tr('Informasi Akun & Kontak Pemulihan', 'Account & Recovery Info'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.email_outlined,
                      settings.tr('Email Kampus / Pemulihan', 'Campus / Recovery Email'),
                      user?.email ?? '-',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      Icons.badge_outlined,
                      'NIM / NIP',
                      user?.nomorInduk ?? '-',
                    ),
                    if ((user?.prodi ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.school_outlined,
                        settings.tr('Program Studi / Unit', 'Department / Unit'),
                        user!.prodi,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Simpan Perubahan
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: auth.isLoading ? null : _saveChanges,
                  icon: auth.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    auth.isLoading
                        ? settings.tr('Menyimpan...', 'Saving...')
                        : settings.tr('Simpan Perubahan', 'Save Changes'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
