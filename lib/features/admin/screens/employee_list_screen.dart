// lib/features/admin/screens/employee_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/features/shared/providers/admin_provider.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_radian/core/config/constants.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployees();
    });
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final adminProvider = context.read<AdminProvider>();

    // Use authToken instead of token
    if (authProvider.authToken != null) {
      await adminProvider.loadAssignmentResources(authProvider.authToken!);
    } else {
      // Fallback to shared preferences if authToken is null
      await _loadFromSharedPreferences(adminProvider);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _loadFromSharedPreferences(AdminProvider adminProvider) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(StorageKeys.userToken);

      if (token != null && token.isNotEmpty) {
        await adminProvider.loadAssignmentResources(token);
      } else {
        print('No token found in shared preferences');
      }
    } catch (e) {
      print('Error loading from shared preferences: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEmployees,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminProvider.employees.isEmpty
          ? const Center(child: Text('No employees found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: adminProvider.employees.length,
              itemBuilder: (context, index) {
                final employee = adminProvider.employees[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[800],
                      child: Text(
                        employee['name']?.toString().substring(0, 1) ?? 'E',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      employee['name']?.toString() ?? 'Unknown Employee',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('ID: ${employee['custom_id']}'),
                        Text('Email: ${employee['email'] ?? 'N/A'}'),
                        Text('DB ID: ${employee['id']}'),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.engineering,
                      color: Colors.green,
                    ),
                    onTap: () {
                      // You can add employee details view here
                    },
                  ),
                );
              },
            ),
    );
  }
}
