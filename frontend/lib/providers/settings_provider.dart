import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const _keyTheme = 'pref_theme_mode';
  static const _keyLang = 'pref_language_code';
  static const _keyNotifAll = 'pref_notifications_enabled';
  static const _keyNotifPending = 'pref_notify_pending';
  static const _keyNotifProcess = 'pref_notify_process';
  static const _keyNotifDone = 'pref_notify_done';

  ThemeMode _themeMode = ThemeMode.light;
  String _languageCode = 'id';
  bool _notificationsEnabled = true;
  bool _notifyPending = true;
  bool _notifyProcess = true;
  bool _notifyDone = true;

  ThemeMode get themeMode => _themeMode;
  String get languageCode => _languageCode;
  bool get isEnglish => _languageCode == 'en';
  bool get notificationsEnabled => _notificationsEnabled;
  bool get notifyPending => _notifyPending;
  bool get notifyProcess => _notifyProcess;
  bool get notifyDone => _notifyDone;

  String tr(String idText, String enText) => isEnglish ? enText : idText;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_keyTheme) ?? 'light';
      _themeMode = _parseThemeMode(savedTheme);
      _languageCode = prefs.getString(_keyLang) ?? 'id';
      _notificationsEnabled = prefs.getBool(_keyNotifAll) ?? true;
      _notifyPending = prefs.getBool(_keyNotifPending) ?? true;
      _notifyProcess = prefs.getBool(_keyNotifProcess) ?? true;
      _notifyDone = prefs.getBool(_keyNotifDone) ?? true;
    } catch (_) {}
  }

  ThemeMode _parseThemeMode(String raw) {
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyTheme, _themeModeToString(mode));
    } catch (_) {}
  }

  Future<void> setLanguage(String code) async {
    if (code != 'id' && code != 'en') return;
    _languageCode = code;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLang, code);
    } catch (_) {}
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyNotifAll, enabled);
    } catch (_) {}
  }

  Future<void> setStatusNotification({
    bool? pending,
    bool? process,
    bool? done,
  }) async {
    if (pending != null) _notifyPending = pending;
    if (process != null) _notifyProcess = process;
    if (done != null) _notifyDone = done;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyNotifPending, _notifyPending);
      await prefs.setBool(_keyNotifProcess, _notifyProcess);
      await prefs.setBool(_keyNotifDone, _notifyDone);
    } catch (_) {}
  }

  Future<int> clearLocalCache() async {
    int clearedCount = 0;

    // Bersihkan cache gambar dalam memori Flutter
    final imageCache = PaintingBinding.instance.imageCache;
    clearedCount += imageCache.currentSize;
    imageCache.clear();
    imageCache.clearLiveImages();

    // Bersihkan data draf/cache sementara di SharedPreferences tanpa menghapus server_host atau pengaturan
    try {
      final prefs = await SharedPreferences.getInstance();
      final tempKeys = prefs.getKeys().where(
        (k) => k.startsWith('draft_') || k.startsWith('cache_') || k.startsWith('temp_'),
      ).toList();
      for (final key in tempKeys) {
        await prefs.remove(key);
        clearedCount++;
      }
    } catch (_) {}

    notifyListeners();
    return clearedCount;
  }
}
