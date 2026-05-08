// lib/screens/authorized_users/authorized_users_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'authorized_users_controller.dart';
import 'authorized_users_view.dart';

class AuthorizedUsersScreen extends StatelessWidget {
  const AuthorizedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthorizedUsersController(),
      child: Consumer<AuthorizedUsersController>(
        builder: (context, controller, _) => AuthorizedUsersView(controller: controller),
      ),
    );
  }
}
