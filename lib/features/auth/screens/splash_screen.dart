// lib/features/auth/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/utils/role_guard.dart';
import 'package:solar_radian/features/admin/screens/dashboard_screen.dart';
import 'package:solar_radian/features/employee/screens/dashboard_screen.dart'
    as emp;
import 'package:solar_radian/features/user/screens/dashboard_screen.dart'
    as usr;
import 'package:solar_radian/features/super_admin/screens/dashboard_screen.dart'
    as super_admin; // Add this import
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    // Add delay to ensure build is complete
    await Future.delayed(const Duration(milliseconds: 500));

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkLoginStatus();

    _navigate(authProvider);
  }

  void _navigate(AuthProvider authProvider) {
    if (authProvider.isLoggedIn) {
      final role = authProvider.role;

      Widget targetScreen = RoleGuard.handleRoute(
        role: role,
        adminScreen: const AdminDashboardScreen(),
        employeeScreen: const emp.EmployeeDashboardScreen(),
        userScreen: const usr.UserDashboardScreen(),
        superAdminScreen:
            const super_admin.SuperAdminDashboardScreen(), // Add this
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => targetScreen),
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      body: Center(
        child: Image.asset(
          'assets/images/applogo.jpg',
          width: 200,
          height: 200,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
