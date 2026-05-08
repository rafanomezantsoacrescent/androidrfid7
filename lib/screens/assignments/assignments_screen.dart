// lib/screens/assignments/assignments_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'assignments_controller.dart';
import 'assignments_view.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AssignmentsController(),
      child: Consumer<AssignmentsController>(
        builder: (context, controller, _) => AssignmentsView(controller: controller),
      ),
    );
  }
}
