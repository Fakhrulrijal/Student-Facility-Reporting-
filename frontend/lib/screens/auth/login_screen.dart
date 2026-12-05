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
  const LoginScreen({Key? key}) : super(key: key);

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
                hintText: 'Contoh: 192.168.1.8',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.laptop),
              ),
            ),
            const SizedBox(height: 8),
            Text(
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
                if (mounted) {
                  Navigator.pop(ctx);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('IP Server tersimpan: ${ApiService.customHost}'),
                      backgroundColor: const Color(0xFF16A34A),
                    ),
                  );
                }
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

    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Server IP Indicator / Configurator
                Align(
                  alignment: Alignment.topRight,
                  child: ActionChip(
                    avatar: Icon(Icons.wifi, size: 14, color: context.primaryCol),
                    label: Text(
                      'Server: ${ApiService.customHost}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.primaryCol),
                    ),
                    onPressed: _showServerConfigDialog,
                  ),
                ),
                const SizedBox(height: 8),

                // Header Logo & Branding
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.primaryCol.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: 40,
                      color: context.primaryCol,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Selamat Datang',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pelaporan Fasilitas Kampus',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),

                // Error Banner jika ada kegagalan autentikasi (Mockup Slide 3)
                if (_globalError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: context.isDark ? Colors.red.withValues(alpha: 0.14) : const Color(0xFFFFF5F5),
                      borderRadius: BorderRadius.circular(8),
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
                              color: context.isDark ? Colors.red.shade200 : Colors.red.shade800,
                              fontSize: 13,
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
                  prefixIcon: Icon(Icons.badge_outlined, color: context.primaryCol),
                ),
                const SizedBox(height: 18),

                // Input Password
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Masukkan password Anda',
                  obscureText: _obscurePassword,
                  errorText: _passwordError,
                  prefixIcon: Icon(Icons.lock_outline_rounded, color: context.primaryCol),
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
                const SizedBox(height: 24),

                // Tombol Login
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _validateAndLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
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
                const SizedBox(height: 18),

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
                const SizedBox(height: 36),

                // Simulation Box (Sesuai Diagram Mockup Slide 2 & 3)
                Container(
                  padding: const EdgeInsets.all(14),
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
                            avatar: const Icon(Icons.person, size: 16, color: Color(0xFF1E3A8A)),
                            label: const Text('Login Mahasiswa (Andrean)'),
                            onPressed: () => _simulateLogin(nim: '12345678', password: 'password123'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.admin_panel_settings, size: 16, color: Colors.purple),
                            label: const Text('Login Admin Fasilitas'),
                            onPressed: () => _simulateLogin(nim: '19850101', password: 'password123'),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.error_outline, size: 16, color: Colors.red),
                            label: const Text('Uji Skenario Gagal'),
                            onPressed: () => _simulateLogin(nim: '12345678', password: 'wrongPassword'),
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
    );
  }
}
