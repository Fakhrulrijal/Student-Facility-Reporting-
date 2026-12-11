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
  static const Color _unisdaGreen = Color(0xFF0E5E52);
  static const Color _loginButtonTeal = Color(0xFF16B88D);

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
                hintText: 'Contoh: 192.168.110.34',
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

  Widget _buildGlassInfoPanel({required bool isWide}) {
    final panel = Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 36 : 20,
        vertical: isWide ? 32 : 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isWide
              ? [
                  Colors.white.withValues(alpha: 0.16),
                  Colors.white.withValues(alpha: 0.06),
                ]
              : [
                  Colors.white.withValues(alpha: 0.22),
                  Colors.black.withValues(alpha: 0.12),
                ],
        ),
        borderRadius: isWide
            ? const BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              )
            : const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: isWide ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
          mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
          children: [
            // Branding Kampus di Kiri Atas Panel Kaca
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      'assets/images/unisda_logo.jpg',
                      width: 34,
                      height: 34,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Universitas Islam Darul 'Ulum\nLamongan",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      shadows: [
                        Shadow(color: Colors.black45, blurRadius: 6),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            if (isWide) const Spacer(),
            if (!isWide) const SizedBox(height: 18),

            // Judul Utama & Kalimat Penjelasan di Tengah Panel Kaca (Sesuai Referensi)
            const Text(
              'UNISDA FACILITY REPORTING',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                height: 1.15,
                shadows: [
                  Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 2)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sistem pelaporan fasilitas kampus UNISDA untuk pengaduan kerusakan sarana prasarana, pelacakan status perbaikan, dan pemantauan tindak lanjut secara cepat dan transparan.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 13.5,
                height: 1.55,
                fontWeight: FontWeight.w400,
                shadows: const [
                  Shadow(color: Colors.black45, blurRadius: 6),
                ],
              ),
            ),

            if (isWide) const Spacer(),
            SizedBox(height: isWide ? 16 : 16),

            // Chip IP Server rapi di bagian bawah panel kaca
            InkWell(
              onTap: _showServerConfigDialog,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_rounded, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'Server: ${ApiService.customHost}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    );

    // BackdropFilter hanya di layar desktop non-scroll agar scrolling web di HP tetap 60fps mulus
    if (isWide) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
        child: panel,
      );
    }
    return panel;
  }

  Widget _buildLoginFormCard(BuildContext context, AuthProvider auth, {required bool isWide}) {
    final isDark = context.isDark;
    final accentColor = isDark ? const Color(0xFF34D399) : _unisdaGreen;
    final titleColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Container(
      color: context.surfaceBg,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 20,
        vertical: isWide ? 28 : 22,
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Login Pengguna',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pelaporan Fasilitas Kampus · Masuk ke akun Anda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),

              // Error Banner jika gagal login
              if (_globalError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.red.withValues(alpha: 0.16) : const Color(0xFFFFF5F5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade400, size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _globalError!,
                          style: TextStyle(
                            color: isDark ? Colors.red.shade200 : Colors.red.shade800,
                            fontSize: 12,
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
                borderRadius: 8,
                prefixIcon: Icon(Icons.badge_outlined, color: accentColor, size: 20),
              ),
              const SizedBox(height: 12),

              // Input Password
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Masukkan password Anda',
                obscureText: _obscurePassword,
                errorText: _passwordError,
                borderRadius: 8,
                prefixIcon: Icon(Icons.lock_outline_rounded, color: accentColor, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: context.textSecondary,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Ingat saya & Lupa password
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
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: _rememberMe,
                            activeColor: _loginButtonTeal,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            onChanged: (val) => setState(() => _rememberMe = val ?? true),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ingat saya',
                          style: TextStyle(fontSize: 12, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _showForgotPasswordDialog,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Lupa password?',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tombol Login (warna teal cerah sesuai referensi) & Buat Akun
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _validateAndLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _loginButtonTeal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.2,
                                ),
                              )
                            : const Text(
                                'Login',
                                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accentColor,
                          side: BorderSide(color: accentColor, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Buat Akun',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Simulasi & Pengujian Skenario
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.subtleBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: context.borderCol),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '⚡ SIMULASI & PENGUJIAN SKENARIO:',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: context.textSecondary,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(Icons.person, size: 14, color: accentColor),
                          label: const Text('Login Mahasiswa (Andrean)', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _simulateLogin(nim: '12345678', password: 'password123'),
                        ),
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.admin_panel_settings, size: 14, color: Colors.purple),
                          label: const Text('Login Admin Fasilitas', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _simulateLogin(nim: '19850101', password: 'password123'),
                        ),
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.error_outline, size: 14, color: Colors.red),
                          label: const Text('Uji Skenario Gagal', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _simulateLogin(nim: '12345678', password: 'wrongPassword'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Footer
              Text(
                'Dengan masuk, Anda menyetujui ketentuan pelaporan fasilitas kampus Universitas Islam Darul \'Ulum Lamongan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: context.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Foto Kampus UNISDA Full-Screen (di-cache agar tidak repaint saat scroll)
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/unisda_bg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                ),
                // Overlay tipis sekali agar foto latar tetap terang dan tajam
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.06),
                        Colors.black.withValues(alpha: 0.16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Konten Kartu Login Terpusat (Responsif Laptop & HP)
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 820;

                if (isWide) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1000,
                          maxHeight: 615,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.22),
                                blurRadius: 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 13,
                                  child: _buildGlassInfoPanel(isWide: true),
                                ),
                                Expanded(
                                  flex: 9,
                                  child: _buildLoginFormCard(context, auth, isWide: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // Tampilan Responsif HP / Layar Sempit (< 820px)
                return Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: RepaintBoundary(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildGlassInfoPanel(isWide: false),
                                _buildLoginFormCard(context, auth, isWide: false),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
