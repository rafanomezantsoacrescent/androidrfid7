// lib/screens/devices/devices_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'devices_controller.dart';
import 'devices_view.dart';

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DevicesController(),
      child: Consumer<DevicesController>(
        builder: (context, controller, _) => DevicesView(controller: controller),
      ),
    );
  }
}
