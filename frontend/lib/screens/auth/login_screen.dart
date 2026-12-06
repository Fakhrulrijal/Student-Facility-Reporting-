import 'dart:ui';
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
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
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

  void _showServerConfigDialog() {
    final controller = TextEditingController(text: ApiService.customHost);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_tethering, color: Color(0xFF1E3A8A)),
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
                hintText: 'Contoh: 192.168.1.90',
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
              backgroundColor: const Color(0xFF1E3A8A),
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.isDark;
    final glassFill = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.76);
    final glassBorder = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.65);
    final inputGlassFill = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.72);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background Gedung UNISDA
          Image.asset(
            'assets/images/unisda_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // 2. Gradient overlay halus agar kontras terjaga tanpa menutupi foto
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        Colors.black.withValues(alpha: 0.55),
                        const Color(0xFF0F172A).withValues(alpha: 0.68),
                      ]
                    : [
                        Colors.black.withValues(alpha: 0.20),
                        const Color(0xFF0F172A).withValues(alpha: 0.42),
                      ],
              ),
            ),
          ),

          // 3. Konten Login dengan Efek Blur & Border Radius
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Server IP Indicator / Configurator (Frosted Blur Pill)
                      Align(
                        alignment: Alignment.topRight,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: ActionChip(
                              backgroundColor: glassFill,
                              side: BorderSide(color: glassBorder),
                              avatar: Icon(Icons.wifi, size: 14, color: context.primaryCol),
                              label: Text(
                                'Server: ${ApiService.customHost}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: context.primaryCol,
                                ),
                              ),
                              onPressed: _showServerConfigDialog,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Card Utama Login dengan Border Radius + Frosted Blur Effect
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
                            decoration: BoxDecoration(
                              color: glassFill,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: glassBorder, width: 1.3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.20),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Header Logo & Branding dalam Kotak Teks Blur + Border Radius
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white.withValues(alpha: 0.06)
                                            : Colors.white.withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(color: glassBorder),
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 64,
                                            height: 64,
                                            decoration: BoxDecoration(
                                              color: context.primaryCol.withValues(alpha: 0.14),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.account_balance_rounded,
                                              size: 36,
                                              color: context.primaryCol,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            'Selamat Datang',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: context.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Pelaporan Fasilitas Kampus UNISDA',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: context.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Error Banner jika ada kegagalan autentikasi
                                if (_globalError != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 18),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.red.withValues(alpha: 0.18)
                                          : const Color(0xFFFFF5F5).withValues(alpha: 0.92),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.red.shade300),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.error_outline, color: Colors.red.shade400, size: 20),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _globalError!,
                                            style: TextStyle(
                                              color: isDark ? Colors.red.shade200 : Colors.red.shade800,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Input NIM / NIP (Border Radius 14 + Frosted Fill)
                                CustomTextField(
                                  controller: _nimController,
                                  label: 'NIM / NIP',
                                  hint: 'Masukkan NIM (contoh: 12345678)',
                                  keyboardType: TextInputType.number,
                                  errorText: _nimError,
                                  borderRadius: 14,
                                  customFillColor: inputGlassFill,
                                  prefixIcon: Icon(Icons.badge_outlined, color: context.primaryCol),
                                ),
                                const SizedBox(height: 16),

                                // Input Password (Border Radius 14 + Frosted Fill)
                                CustomTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  hint: 'Masukkan password Anda',
                                  obscureText: _obscurePassword,
                                  errorText: _passwordError,
                                  borderRadius: 14,
                                  customFillColor: inputGlassFill,
                                  prefixIcon: Icon(Icons.lock_outline_rounded, color: context.primaryCol),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: context.textSecondary,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(height: 22),

                                // Tombol Login
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: auth.isLoading ? null : _validateAndLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1E3A8A),
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : const Text(
                                            'Login',
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Navigasi ke Registrasi
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Belum punya akun? ',
                                      style: TextStyle(color: context.textSecondary, fontSize: 14),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Daftar',
                                        style: TextStyle(
                                          color: context.primaryCol,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),

                                // Simulation Box
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.06)
                                        : Colors.white.withValues(alpha: 0.58),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: glassBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '⚡ SIMULASI & PENGUJIAN SKENARIO:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: context.textSecondary,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          ActionChip(
                                            avatar: Icon(Icons.person, size: 16, color: context.primaryCol),
                                            label: const Text('Login Mahasiswa (Andrean)'),
                                            onPressed: () =>
                                                _simulateLogin(nim: '12345678', password: 'password123'),
                                          ),
                                          ActionChip(
                                            avatar: const Icon(Icons.admin_panel_settings,
                                                size: 16, color: Colors.purple),
                                            label: const Text('Login Admin Fasilitas'),
                                            onPressed: () =>
                                                _simulateLogin(nim: '19850101', password: 'password123'),
                                          ),
                                          ActionChip(
                                            avatar: const Icon(Icons.error_outline,
                                                size: 16, color: Colors.red),
                                            label: const Text('Uji Skenario Gagal'),
                                            onPressed: () =>
                                                _simulateLogin(nim: '12345678', password: 'wrongPassword'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
