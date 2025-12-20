import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final pass2Ctrl = TextEditingController();

  String? errorText;

  Future<void> register() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final pass2 = pass2Ctrl.text.trim();

    if (email.isEmpty || pass.isEmpty || pass2.isEmpty) {
      setState(() => errorText = "Vui lòng nhập đầy đủ thông tin");
      return;
    }

    if (!email.contains("@")) {
      setState(() => errorText = "Email không hợp lệ");
      return;
    }

    if (pass.length < 6) {
      setState(() => errorText = "Mật khẩu phải từ 6 ký tự");
      return;
    }

    if (pass != pass2) {
      setState(() => errorText = "Mật khẩu không khớp");
      return;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );
      Navigator.pop(context); // quay lại login
    } on FirebaseAuthException catch (e) {
      setState(() => errorText = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng ký")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Mật khẩu"),
            ),
            TextField(
              controller: pass2Ctrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Nhập lại mật khẩu"),
            ),
            const SizedBox(height: 12),
            if (errorText != null)
              Text(errorText!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: register,
              child: const Text("Đăng ký"),
            ),
          ],
        ),
      ),
    );
  }
}
