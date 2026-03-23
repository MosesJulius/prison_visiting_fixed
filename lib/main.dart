import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:prison_visiting_fixed/screen/forgot_password.dart';
import 'package:prison_visiting_fixed/screen/request_visit.dart';
import 'package:prison_visiting_fixed/screen/schedule_screen.dart';
import 'package:prison_visiting_fixed/screen/signin_screen.dart';
import 'package:prison_visiting_fixed/screen/signup_screen.dart';
import 'package:prison_visiting_fixed/screen/navigation_provider.dart';
import 'package:prison_visiting_fixed/screen/home_screen.dart';
import 'package:prison_visiting_fixed/screen/admin_login_screen.dart';
import 'package:prison_visiting_fixed/screen/network_test_screen.dart';
import 'package:prison_visiting_fixed/team/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => NavigationProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Check if running on web
    if (kIsWeb) {
      // Web version - show admin interface
      return MaterialApp(
        title: 'Prison Visit Admin Dashboard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AdminWebInterface(),
      );
    } else {
      // Mobile version - show user interface
      return MaterialApp(
        title: 'Prison Visit App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/home',
        routes: {
          '/home': (context) => const HomeScreen(),
          '/signin': (context) => const SigninScreen(),
          '/visiting': (context) => const SignupScreen(),
          '/forgot': (context) => const ForgotPasswordScreen(),
          '/schedule': (context) => const ScheduleScreen(),
          '/request': (context) => const RequestVisit(),
          '/network-test': (context) => const NetworkTestScreen(),
        },
      );
    }
  }
}

class AdminWebInterface extends StatelessWidget {
  const AdminWebInterface({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminLoginScreen();
  }
}
