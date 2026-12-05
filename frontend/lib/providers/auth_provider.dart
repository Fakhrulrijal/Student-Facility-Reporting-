import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null && _token != null;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _authService.login(identifier, password);
      _token = res['token'];
      _user = res['user'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nama,
    required String nomorInduk,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _authService.register(
        nama: nama,
        nomorInduk: nomorInduk,
        email: email,
        password: password,
        role: role,
      );
      _token = res['token'];
      _user = res['user'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String nama,
    required String telepon,
    List<int>? avatarBytes,
    String? avatarFilename,
  }) async {
    if (_token == null) {
      _errorMessage = 'Sesi login tidak ditemukan. Silakan login kembali.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserModel updatedUser;
      if (avatarBytes != null && avatarBytes.isNotEmpty) {
        updatedUser = await _authService.uploadProfileAvatar(
          token: _token!,
          bytes: avatarBytes,
          filename: avatarFilename ?? 'avatar.jpg',
        );
        _user = updatedUser;
      }

      updatedUser = await _authService.updateProfile(
        token: _token!,
        nama: nama,
        telepon: telepon,
      );
      _user = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _user = null;
    _token = null;
    notifyListeners();
  }
}
