//lib/features/auth/widgets/login_form.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);

        // Use your provider's login method that calls the API and sets state
        final success = await authProvider.loginWithApi(_email, _password);

        Navigator.pop(context); // remove loading dialog

        if (!success) {
          _showError('Invalid email or password');
          return;
        }

        // Navigate based on user role saved in provider
        switch (authProvider.role) {
          case UserRole.admin:
            Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
            break;
          case UserRole.employee:
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.employeeDashboard,
            );
            break;
          case UserRole.customer:
          default:
            Navigator.pushReplacementNamed(context, AppRoutes.userDashboard);
            break;
        }
      } catch (e) {
        Navigator.pop(context); // remove loading dialog
        _showError('Login failed. Please try again.');
      }
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Login Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Email'),
            onSaved: (value) => _email = value?.trim() ?? '',
            validator: (value) =>
                value == null || value.isEmpty ? 'Enter email' : null,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          TextFormField(
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            onSaved: (value) => _password = value ?? '',
            validator: (value) =>
                value == null || value.isEmpty ? 'Enter password' : null,
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _submit, child: const Text('Login')),
        ],
      ),
    );
  }
}
