// lib/screens/access_logs/access_logs_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'access_logs_controller.dart';
import 'access_logs_view.dart';

class AccessLogsScreen extends StatelessWidget {
  const AccessLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AccessLogsController(),
      child: Consumer<AccessLogsController>(
        builder: (context, controller, _) => AccessLogsView(controller: controller),
      ),
    );
  }
}
