// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'services/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'widgets/app_shell.dart';
import 'models/models.dart'; // Import ajouté pour AppRole

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.bgDark,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final auth = AuthProvider();
  await auth.initialize();

  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: const RfidApp(),
    ),
  );
}

class RfidApp extends StatelessWidget {
  const RfidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RFID Door Platform',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const Scaffold(
            backgroundColor: AppTheme.bgDark,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          );
        }
        
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        // Passage du rôle à l'AppShell pour filtrer les menus
        return AppShell(
          role: auth.isAdmin ? AppRole.admin : AppRole.agent,
        );
      },
    );
  }
}