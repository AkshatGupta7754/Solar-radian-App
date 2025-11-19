import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/employee/screens/quotation_form_screen.dart';
import 'package:solar_radian/features/employee/screens/quotation_list_screen.dart';

class EmployeeNavigationDrawer extends StatelessWidget {
  const EmployeeNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Drawer(
      child: Column(
        children: [
          Container(
            height: 48,
            width: double.infinity,
            color: Colors.green[600],
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text(
              'Menu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            child: ListView(
              children: [
                _buildTile(context, 'Dashboard', AppRoutes.employeeDashboard),
                _buildTile(context, 'Task List', AppRoutes.taskList),

                // ✅ New items
                ListTile(
                  leading: const Icon(Icons.receipt),
                  title: const Text('Generate Quotation'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QuotationFormScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.list),
                  title: const Text('My Quotations'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const QuotationListScreen(isAdmin: false),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              authProvider.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  ListTile _buildTile(BuildContext context, String title, String routeName) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Close drawer
        Navigator.pushNamed(context, routeName); // Navigate
      },
    );
  }
}
