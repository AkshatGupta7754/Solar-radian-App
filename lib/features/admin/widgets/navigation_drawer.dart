//lib/features/admin/widgets/navigation_drawer.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/employee/screens/quotation_list_screen.dart'; // Add import

class AdminNavigationDrawer extends StatelessWidget {
  const AdminNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Drawer(
      child: SafeArea(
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
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 4),

            Expanded(
              child: ListView(
                children: [
                  _buildTile(context, 'Dashboard', AppRoutes.adminDashboard),
                  //_buildTile(context, 'Manage Tasks', AppRoutes.manageTasks),
                  _buildTile(
                    context,
                    'Manage Attendance',
                    AppRoutes.manageAttendance,
                  ),
                  //_buildTile(context, 'Manage Leaves', AppRoutes.manageLeaves),

                  // ✅ New All Quotations item
                  ListTile(
                    leading: const Icon(Icons.list_alt),
                    title: const Text('All Quotations'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const QuotationListScreen(isAdmin: true),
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
      ),
    );
  }

  ListTile _buildTile(BuildContext context, String title, String routeName) {
    return ListTile(
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, routeName);
      },
    );
  }
}
