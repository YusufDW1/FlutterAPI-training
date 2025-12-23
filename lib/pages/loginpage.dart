import 'package:flutter/material.dart';
import 'package:api_training/auth_service.dart';
import 'homepage.dart';
import 'registerpage.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final AuthService _authService = AuthService();

  void _handleLogin() async {
    String email = _emailController.text;
    String password = _passController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Isi email dan password!")));
      return;
    }

    // Panggil fungsi LOGIN (bukan register lagi)
    bool success = await _authService.login(email, password);

    if (success) {
      // Jika login sukses, token & data sudah tersimpan otomatis oleh AuthService
      // Langsung pindah ke HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Email atau Password salah!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Masuk Aplikasi")),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: _handleLogin,
        backgroundColor: Colors.green, // Beda warna biar variasi
        child: Icon(Icons.login), // Ikon pintu masuk
      ),

      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Login",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 30),

            // 1. INPUT EMAIL
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),

            // 2. INPUT PASSWORD
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(Icons.key),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),
            // Tombol pindah ke Register
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => RegisterPage()),
                );
              },
              child: Text("Belum punya akun? Daftar sekarang"),
            ),
          ],
        ),
      ),
    );
  }
}
