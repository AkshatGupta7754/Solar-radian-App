// lib/features/admin/screens/customer_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/features/shared/providers/admin_provider.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_radian/core/config/constants.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCustomers();
    });
  }

  Future<void> _loadCustomers() async {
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
        title: const Text('Customers'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCustomers,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminProvider.customers.isEmpty
          ? const Center(child: Text('No customers found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: adminProvider.customers.length,
              itemBuilder: (context, index) {
                final customer = adminProvider.customers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[800],
                      child: Text(
                        customer['name']?.toString().substring(0, 1) ?? 'C',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      customer['name']?.toString() ?? 'Unknown Customer',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('ID: ${customer['custom_id']}'),
                        Text('Email: ${customer['email'] ?? 'N/A'}'),
                        if (customer['phone'] != null)
                          Text('Phone: ${customer['phone']}'),
                        Text('DB ID: ${customer['id']}'),
                      ],
                    ),
                    trailing: const Icon(Icons.person, color: Colors.blue),
                    onTap: () {
                      // You can add customer details view here
                    },
                  ),
                );
              },
            ),
    );
  }
}
