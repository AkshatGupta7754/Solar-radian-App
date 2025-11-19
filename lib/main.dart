// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/shared/providers/admin_provider.dart';
import 'package:solar_radian/features/shared/providers/connectivity_provider.dart';
import 'package:solar_radian/features/auth/screens/reset_password_screen.dart';
import 'package:solar_radian/features/auth/screens/forgot_password_screen.dart';
import 'package:solar_radian/features/auth/screens/verify_otp_screen.dart';
import 'package:solar_radian/features/employee/screens/employee_project_detail.dart';
import 'package:solar_radian/core/models/project_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..checkLoginStatus(),
        ),
        ChangeNotifierProvider<AdminProvider>(create: (_) => AdminProvider()),
        ChangeNotifierProvider<ConnectivityProvider>(
          create: (_) => ConnectivityProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Solar Radian',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.teal,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            elevation: 4,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
        initialRoute: AppRoutes.splash,
        routes: {
          ...AppRoutes.routes,
          AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
        },
        onGenerateRoute: (settings) {
          // Handle OTP verification screen
          if (settings.name == AppRoutes.verifyOtp) {
            final args = settings.arguments as Map<String, dynamic>?;
            final email = args?['email'] as String?;

            if (email == null) {
              // Fallback if no email is provided
              return MaterialPageRoute(
                builder: (context) => const ForgotPasswordScreen(),
                settings: settings,
              );
            }

            return MaterialPageRoute(
              builder: (context) => VerifyOtpScreen(email: email),
              settings: settings,
            );
          }

          // Handle reset password screen
          if (settings.name == AppRoutes.resetPassword) {
            final args = settings.arguments as Map<String, dynamic>?;

            if (args != null &&
                args['email'] != null &&
                args['resetToken'] != null) {
              return MaterialPageRoute(
                builder: (context) => ResetPasswordScreen(
                  email: args['email'] as String,
                  resetToken: args['resetToken'] as String,
                ),
                settings: settings,
              );
            } else {
              // Invalid arguments, redirect to forgot password
              return MaterialPageRoute(
                builder: (context) => const ForgotPasswordScreen(),
                settings: settings,
              );
            }
          }

          // Handle employee project detail screen
          if (settings.name == AppRoutes.employeeProjectDetail) {
            final project = settings.arguments as ProjectModel;
            return MaterialPageRoute(
              builder: (context) => EmployeeProjectDetail(project: project),
              settings: settings,
            );
          }

          return null;
        },
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('Page Not Found')),
              body: const Center(
                child: Text('The requested page could not be found.'),
              ),
            ),
          );
        },
      ),
    );
  }
}
