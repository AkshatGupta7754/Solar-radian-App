import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/config/app_routes.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class UserNavigationDrawer extends StatelessWidget {
  const UserNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Drawer(
      child: SafeArea(
        // ✅ Ensures drawer respects system UI (status bar, notch)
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
                  _buildTile(context, 'Home', AppRoutes.userDashboard),
                  _buildTile(
                    context,
                    'Project Progress',
                    AppRoutes.projectProgress,
                  ),
                  _buildTile(context, 'About', '/user/about'),
                  _buildTile(context, 'Rooftop Solar', '/user/rooftop'),
                  _buildTile(context, 'PM Surya Ghar', '/user/pm-surya'),
                  _buildTile(context, 'Delhi Policy', '/user/delhi-policy'),
                  _buildTile(context, 'Blog', '/user/blog'),
                  _buildTile(context, 'Become a Partner', '/user/partner'),
                  _buildTile(context, 'Contact', '/user/contact'),
                ],
              ),
            ),

            const Divider(height: 1),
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
        Navigator.pop(context); // Close the drawer
        Navigator.pushNamed(context, routeName);
      },
    );
  }
}
