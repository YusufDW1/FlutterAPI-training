import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();
  final String _baseUrl = 'https://freeapi.tahuaci.com/api';

  // --- 1. REGISTER (Hanya Daftar, tidak auto login) ---
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      print('Register Status: ${response.statusCode}');

      // Jika berhasil (201 Created), kembalikan true
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('Gagal Register: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error Register: $e');
      return false;
    }
  }

  // --- 2. LOGIN (Simpan Token & Data User) ---
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'), // Endpoint Login
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('Login Status: ${response.statusCode}');
      print('Login Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // -- LOGIKA MENYESUAIKAN STRUKTUR API --
        // Kita perlu tahu struktur JSON response API-nya.
        // Asumsi struktur: { "token": "abc...", "user": { "name": "Budi", "email": "..." } }
        // Atau struktur: { "data": { "token": "...", "user": ... } }

        // Coba ambil token (sesuaikan dengan log console nanti jika error)
        String token = data['token'] ?? data['data']?['token'] ?? 'TokenKosong';

        // Coba ambil user info
        Map<String, dynamic> user = data['user'] ?? data['data']?['user'] ?? {};
        String name = user['name'] ?? 'User';
        String emailAPI = user['email'] ?? email;

        // --- SIMPAN SESUAI REQUEST ---

        // 1. Token di Secure Storage
        await _storage.write(key: 'auth_token', value: token);

        // 2. Nama & Email di SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name', name);
        await prefs.setString('user_email', emailAPI);

        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Error Login: $e');
      return false;
    }
  }

  // --- LOAD DATA (Untuk Homepage) ---
  Future<Map<String, String?>> loadUserData() async {
    String? token = await _storage.read(
      key: 'auth_token',
    ); // Ambil dari Secure Storage

    final prefs = await SharedPreferences.getInstance();
    String? name = prefs.getString('user_name'); // Ambil dari SharedPref
    String? email = prefs.getString('user_email'); // Ambil dari SharedPref

    return {'token': token, 'name': name, 'email': email};
  }

  // --- LOGOUT ---
  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
