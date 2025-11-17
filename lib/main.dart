// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/app_widgets.dart';
import 'services/firebase_service.dart';
import 'auth/auth_controller.dart';
import 'auth/sign_in_screen.dart';
import 'home/home_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/add_user_screen.dart';
import 'screens/users_list_screen.dart';
import 'screens/vehicle_overview_screen.dart';
import 'screens/add_vehicle_screen.dart';
import 'screens/financial_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Quick guard check (cheap).
  if (Firebase.apps.any((a) => a.name == defaultFirebaseAppName)) {
    debugPrint('Firebase default app already exists — skipping initializeApp.');
  } else {
    // 2) Try to initialize; catch duplicate-app and ignore it (no crash, no noisy stack).
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      debugPrint('Firebase.initializeApp completed.');
    } on FirebaseException catch (e) {
      // If plugin throws duplicate-app, swallow it quietly and continue.
      if (e.code == 'duplicate-app' || (e.message?.contains('already exists') ?? false)) {
        // Another side initialized simultaneously — safe to continue using the existing app.
        debugPrint('initializeApp skipped because default app already exists (race).');
      } else {
        // Something else is wrong — log (but don't crash).
        debugPrint('Firebase.initializeApp failed: ${e.code} ${e.message}');
      }
    } catch (e) {
      // Non-Firebase exceptions — log but keep app running.
      debugPrint('Firebase.initializeApp unknown error: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final firebase = FirebaseService();
    final authController = AuthController(firebase);

    return MaterialApp(
      title: 'Akshaya Cars',
      theme: AppWidgets.theme(),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => SignInScreen(controller: authController),
        '/home': (context) => const HomeScreen(),
        '/admin': (context) => const AdminDashboardScreen(),
        '/add_user': (context) => const AddUserScreen(),
        '/users': (context) => const UsersListScreen(),
        '/vehicles': (context) => const VehicleOverviewScreen(),
        '/add_vehicle': (context) => const AddVehicleScreen(),
        '/financial': (context) => const FinancialScreen(),
      },
    );
  }
}
