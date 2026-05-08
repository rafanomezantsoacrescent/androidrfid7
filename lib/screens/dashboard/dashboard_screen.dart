// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../services/auth_provider.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/app_shell.dart';
import 'dashboard_controller.dart';
import 'admin_dashboard.dart';
import 'agent_dashboard.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardController(),
      child: Consumer<DashboardController>(
        builder: (context, controller, _) {
          final auth = context.watch<AuthProvider>();
          final user = auth.currentUser;
          final isAdmin = auth.isAdmin;
          
          // Infos de l'utilisateur connecté
          final userName = user?.firstName ?? '';
          final userProfileImage = user?.profileImage;

          if (controller.loading && controller.stats == null) {
            return const Scaffold(
              backgroundColor: AppTheme.bgDark,
              body: LoadingWidget(message: 'Chargement du tableau de bord...'),
            );
          }

          if (isAdmin) {
            return AdminDashboard(
              stats: controller.stats,
              recentLogs: controller.recentLogs,
              userName: userName,
              userProfileImage: userProfileImage,
              onRefresh: controller.load,
              onNavigate: (index) {
                // Navigation réelle vers l'onglet via l'AppShell
                AppShell.of(context)?.setIndex(index);
              },
            );
          } else {
            return AgentDashboard(
              stats: controller.stats,
              recentLogs: controller.recentLogs,
              userName: userName,
              userProfileImage: userProfileImage,
              onRefresh: controller.load,
            );
          }
        },
      ),
    );
  }
}
