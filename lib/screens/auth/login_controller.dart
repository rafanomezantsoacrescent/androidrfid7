// lib/screens/auth/login_controller.dart
import 'package:flutter/material.dart';
import '../../services/auth_provider.dart';

class LoginController extends ChangeNotifier {
  final emailCtrl = TextEditingController(text: 'admin@rfid.local');
  final passCtrl = TextEditingController(text: 'admin1234');
  final formKey = GlobalKey<FormState>();
  
  bool obscure = true;

  void toggleObscure() {
    obscure = !obscure;
    notifyListeners();
  }

  Future<bool> submit(AuthProvider auth) async {
    if (!formKey.currentState!.validate()) return false;
    return await auth.login(emailCtrl.text.trim(), passCtrl.text);
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }
}
