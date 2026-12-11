import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/report_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/analytics_provider.dart';
import 'providers/priority_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/auth/login_screen.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();
  final settingsProvider = SettingsProvider();
  await settingsProvider.init();
  runApp(StudentFacilityReportingApp(settingsProvider: settingsProvider));
}

ThemeData _buildAppTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final primary = isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E3A8A);
  final secondary = isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);
  final hoverTint = isDark
      ? Colors.white.withValues(alpha: 0.12)
      : const Color(0xFF1E3A8A).withValues(alpha: 0.10);
  final splashTint = isDark
      ? Colors.white.withValues(alpha: 0.20)
      : const Color(0xFF1E3A8A).withValues(alpha: 0.18);

  final overlayProp = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.pressed)) return splashTint;
    if (states.contains(WidgetState.hovered)) return hoverTint;
    if (states.contains(WidgetState.focused)) return hoverTint;
    return null;
  });

  final buttonCursor = const WidgetStatePropertyAll<MouseCursor>(SystemMouseCursors.click);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: const Color(0xFF1E3A8A),
      primary: primary,
      secondary: secondary,
      surface: isDark ? const Color(0xFF1E293B) : Colors.white,
    ),
    scaffoldBackgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
    cardColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    hoverColor: hoverTint,
    splashColor: splashTint,
    highlightColor: hoverTint,
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      foregroundColor: isDark ? Colors.white : const Color(0xFF1E3A8A),
      elevation: 0,
      centerTitle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) return Colors.white.withValues(alpha: 0.24);
          if (states.contains(WidgetState.hovered)) return Colors.white.withValues(alpha: 0.16);
          return null;
        }),
        mouseCursor: buttonCursor,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        overlayColor: overlayProp,
        mouseCursor: buttonCursor,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        overlayColor: overlayProp,
        mouseCursor: buttonCursor,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        overlayColor: overlayProp,
        mouseCursor: buttonCursor,
      ),
    ),
    listTileTheme: ListTileThemeData(
      mouseCursor: buttonCursor,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
      labelStyle: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A)),
    ),
    dividerColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Hindari shader overscroll stretch Material 3 yang berat di browser HP
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

class StudentFacilityReportingApp extends StatelessWidget {
  final SettingsProvider? settingsProvider;

  const StudentFacilityReportingApp({super.key, this.settingsProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => PriorityProvider()),
        settingsProvider != null
            ? ChangeNotifierProvider.value(value: settingsProvider!)
            : ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Student Facility Reporting',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const _AppScrollBehavior(),
          themeMode: settings.themeMode,
          theme: _buildAppTheme(brightness: Brightness.light),
          darkTheme: _buildAppTheme(brightness: Brightness.dark),
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
