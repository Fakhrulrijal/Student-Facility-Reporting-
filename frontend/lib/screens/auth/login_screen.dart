import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_dialog.dart';
import '../../services/api_service.dart';
import '../home/main_navigation_shell.dart';
import '../admin/admin_navigation_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _unisdaGreen = Color(0xFF0E5E52);
  static const Color _unisdaGold = Color(0xFFF5B700);

  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  String? _nimError;
  String? _passwordError;
  String? _globalError;

  @override
  void dispose() {
    _nimController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateAndLogin() async {
    setState(() {
      _nimError = null;
      _passwordError = null;
      _globalError = null;
    });

    final nim = _nimController.text.trim();
    final password = _passwordController.text;

    bool hasError = false;
    if (nim.isEmpty) {
      _nimError = 'NIM atau NIP wajib diisi';
      hasError = true;
    }
    if (password.isEmpty) {
      _passwordError = 'Password wajib diisi';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.login(nim, password);

    if (success && mounted) {
      if (auth.user?.role == 'Admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminNavigationShell()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigationShell()),
        );
      }
    } else if (mounted) {
      setState(() {
        _globalError = auth.errorMessage ?? 'NIM atau password salah. Silakan coba lagi.';
        _passwordError = 'Password tidak cocok';
      });
      ErrorDialog.show(
        context,
        title: 'Login Gagal',
        message: _globalError!,
        buttonText: 'Coba Lagi',
      );
    }
  }

  void _simulateLogin({required String nim, required String password}) {
    _nimController.text = nim;
    _passwordController.text = password;
    _validateAndLogin();
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_reset_rounded, color: _unisdaGreen),
            SizedBox(width: 8),
            Text('Lupa Password?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Silakan hubungi Admin Bagian Sarana & Prasarana atau Biro TI UNISDA Lamongan (sarpras@kampus.ac.id / Ext. 104) untuk melakukan reset kata sandi akun kampus Anda.',
          style: TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _unisdaGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _showServerConfigDialog() {
    final controller = TextEditingController(text: ApiService.customHost);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_tethering, color: _unisdaGreen),
            SizedBox(width: 8),
            Text('Pengaturan IP Server', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan IP laptop server di jaringan Wi-Fi saat ini:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'IP Host Laptop',
                hintText: 'Contoh: 192.168.1.7',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.laptop),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Port backend: :8000',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _unisdaGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newIp = controller.text.trim();
              if (newIp.isNotEmpty) {
                await ApiService.setHost(newIp);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('IP Server tersimpan: ${ApiService.customHost}'),
                    backgroundColor: const Color(0xFF16A34A),
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftFormPanel(BuildContext context, AuthProvider auth, {required bool isWide}) {
    final isDark = context.isDark;
    final accentColor = isDark ? const Color(0xFF34D399) : _unisdaGreen;
    final headingColor = isDark ? Colors.white : const Color(0xFF1E1B4B);

    return Container(
      color: context.surfaceBg,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 42.0 : 22.0,
        vertical: isWide ? 28.0 : 20.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top-Left Logo UNISDA + Nama Kampus + Server Chip
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/unisda_logo.jpg',
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Universitas Islam Darul 'Ulum\nLamongan",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                          color: headingColor,
                        ),
                      ),
                    ),
                    ActionChip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(Icons.wifi, size: 13, color: accentColor),
                      label: Text(
                        'Server: ${ApiService.customHost}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                      onPressed: _showServerConfigDialog,
                    ),
                  ],
                ),
                SizedBox(height: isWide ? 36 : 24),

                // Judul Utama (ganti Welcome Back -> UNISDA FACILITY REPORTING)
                Text(
                  'UNISDA FACILITY REPORTING',
                  style: TextStyle(
                    fontSize: isWide ? 25 : 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pelaporan Fasilitas Kampus · Silakan masuk ke akun Anda.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),

                // Error Banner jika gagal login
                if (_globalError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.red.withValues(alpha: 0.16) : const Color(0xFFFFF5F5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade400, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _globalError!,
                            style: TextStyle(
                              color: isDark ? Colors.red.shade200 : Colors.red.shade800,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Input NIM / NIP
                CustomTextField(
                  controller: _nimController,
                  label: 'NIM / NIP',
                  hint: 'Masukkan NIM (contoh: 12345678)',
                  keyboardType: TextInputType.number,
                  errorText: _nimError,
                  borderRadius: 10,
                  prefixIcon: Icon(Icons.badge_outlined, color: accentColor),
                ),
                const SizedBox(height: 14),

                // Input Password
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Masukkan password Anda',
                  obscureText: _obscurePassword,
                  errorText: _passwordError,
                  borderRadius: 10,
                  prefixIcon: Icon(Icons.lock_outline_rounded, color: accentColor),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: context.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Baris Remember me + Forgot password (sesuai desain foto 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _rememberMe,
                              activeColor: _unisdaGreen,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              onChanged: (val) => setState(() => _rememberMe = val ?? true),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Ingat saya',
                            style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _showForgotPasswordDialog,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Lupa password?',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.red.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Dua Tombol Sejajar: Login & Daftar Akun (sesuai desain foto 1)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _validateAndLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _unisdaGreen,
                            foregroundColor: Colors.white,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Login',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: accentColor,
                            side: BorderSide(color: accentColor, width: 1.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Buat Akun',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Simulasi & Pengujian Skenario (tetap tersedia lengkap)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.subtleBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.borderCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⚡ SIMULASI & PENGUJIAN SKENARIO:',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: context.textSecondary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: Icon(Icons.person, size: 15, color: accentColor),
                            label: const Text('Login Mahasiswa (Andrean)', style: TextStyle(fontSize: 12)),
                            onPressed: () => _simulateLogin(nim: '12345678', password: 'password123'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.admin_panel_settings, size: 15, color: Colors.purple),
                            label: const Text('Login Admin Fasilitas', style: TextStyle(fontSize: 12)),
                            onPressed: () => _simulateLogin(nim: '19850101', password: 'password123'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.error_outline, size: 15, color: Colors.red),
                            label: const Text('Uji Skenario Gagal', style: TextStyle(fontSize: 12)),
                            onPressed: () => _simulateLogin(nim: '12345678', password: 'wrongPassword'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isWide ? 24 : 18),

                // Footer kecil sesuai foto 1
                Text(
                  'Dengan masuk, Anda menyetujui ketentuan pelaporan fasilitas kampus Universitas Islam Darul \'Ulum Lamongan.',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightImagePanel(BuildContext context, {required bool isWide}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/unisda_side.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        // Gradient ringan di tepi bawah agar tombol panah & badge terlihat jelas
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.04),
                Colors.black.withValues(alpha: 0.28),
              ],
            ),
          ),
        ),
        if (isWide)
          Positioned(
            right: 22,
            bottom: 22,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Gedung Kampus UNISDA',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  elevation: 3,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    hoverColor: const Color(0xFFE2E8F0),
                    onTap: _validateAndLogin,
                    child: const SizedBox(
                      width: 40,
                      height: 38,
                      child: Icon(Icons.arrow_forward_rounded, color: _unisdaGreen, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildYellowSeamBadge() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: _unisdaGold,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFE8F1EF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 780;

            if (isWide) {
              // Tampilan Split Screen Desktop / Tablet persis Foto 1
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180, maxHeight: 740),
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.surfaceBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: _unisdaGreen, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildLeftFormPanel(context, auth, isWide: true),
                                ),
                                Expanded(
                                  flex: 5,
                                  child: _buildRightImagePanel(context, isWide: true),
                                ),
                              ],
                            ),
                            // Lingkaran kuning ikonik tepat di garis pemisah tengah (seperti Foto 1)
                            Align(
                              alignment: Alignment.center,
                              child: _buildYellowSeamBadge(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            // Tampilan Responsif HP (< 780px): Foto UNISDA di atas + Form Login di bawah
            return Container(
              color: context.surfaceBg,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SizedBox(
                          height: 190,
                          width: double.infinity,
                          child: _buildRightImagePanel(context, isWide: false),
                        ),
                        Positioned(
                          bottom: -22,
                          right: 24,
                          child: _buildYellowSeamBadge(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildLeftFormPanel(context, auth, isWide: false),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
