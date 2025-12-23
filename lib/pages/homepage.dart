import 'package:flutter/material.dart';
import 'package:api_training/auth_service.dart';
import 'loginpage.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();

  String name = "";
  String email = "";
  String token = "";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await _authService.loadUserData();
    setState(() {
      name = data['name'] ?? "Tidak ada Nama";
      email = data['email'] ?? "Tidak ada Email";
      token = data['token'] ?? "Tidak ada Token";
    });
  }

  void _logout() async {
    await _authService.logout();
    // Kembali ke Login Page
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard User")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: Icon(Icons.person, size: 40),
                title: Text(name),
                subtitle: Text("Disimpan di SharedPreferences"),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.email, size: 40),
                title: Text(email),
                subtitle: Text("Disimpan di SharedPreferences"),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.vpn_key, size: 40),
                title: Text(token.length > 20 ? token.substring(0, 50) : token),
                subtitle: Text("Disimpan di SecureStorage"),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text("Logout", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
