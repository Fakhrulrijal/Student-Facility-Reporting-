import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final http.Client _client = http.Client();

  String _extractError(Map<String, dynamic> data, String fallback) {
    if (data['errors'] != null && data['errors'] is List) {
      return (data['errors'] as List).join('\n');
    }
    if (data['detail'] != null) {
      return data['detail'].toString();
    }
    if (data['message'] != null) {
      return data['message'].toString();
    }
    return fallback;
  }

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    final url = Uri.parse('${ApiService.baseUrl}/api/v1/auth/login');
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nomor_induk_atau_email': identifier,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {
        'token': data['access_token'],
        'user': UserModel.fromJson(data['user']),
      };
    }
    throw Exception(_extractError(data, 'Login gagal. Periksa kredensial Anda.'));
  }

  Future<Map<String, dynamic>> register({
    required String nama,
    required String nomorInduk,
    required String email,
    required String password,
    required String role,
  }) async {
    final url = Uri.parse('${ApiService.baseUrl}/api/v1/auth/register');
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'nomor_induk': nomorInduk,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return {
        'token': data['access_token'],
        'user': UserModel.fromJson(data['user']),
      };
    }
    throw Exception(_extractError(data, 'Registrasi gagal.'));
  }

  Future<UserModel> fetchProfile(String token) async {
    final url = Uri.parse('${ApiService.baseUrl}/api/v1/auth/me');
    final response = await _client.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    }
    throw Exception(_extractError(data, 'Gagal memuat profil pengguna.'));
  }

  Future<UserModel> updateProfile({
    required String token,
    required String nama,
    required String telepon,
  }) async {
    final url = Uri.parse('${ApiService.baseUrl}/api/v1/auth/profile');
    final response = await _client.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'nama': nama,
        'telepon': telepon,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    }
    throw Exception(_extractError(data, 'Gagal menyimpan perubahan profil.'));
  }

  Future<UserModel> uploadProfileAvatar({
    required String token,
    required List<int> bytes,
    required String filename,
  }) async {
    final url = Uri.parse('${ApiService.baseUrl}/api/v1/auth/profile/avatar');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      http.MultipartFile.fromBytes(
        'foto',
        bytes,
        filename: filename.isNotEmpty ? filename : 'avatar.jpg',
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    }
    throw Exception(_extractError(data, 'Gagal mengunggah foto profil.'));
  }
}
