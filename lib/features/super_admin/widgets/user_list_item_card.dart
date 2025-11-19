// lib/features/super_admin/widgets/user_list_item.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Add this import
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/core/services/super_admin_service.dart';
import 'package:solar_radian/features/super_admin/widgets/reset_password_dialog_card.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart'; // Add this import

class UserListItem extends StatelessWidget {
  final UserModel user;
  final VoidCallback onRefresh;

  const UserListItem({super.key, required this.user, required this.onRefresh});

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Get token from AuthProvider
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              final token = authProvider.authToken;

              if (token == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Not authenticated')),
                );
                return;
              }

              final success = await SuperAdminService.deleteUser(
                token: token,
                userId: user.id,
              );

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${user.name} deleted successfully')),
                );
                onRefresh();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to delete user')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ResetPasswordDialog(
        userId: user.id,
        userName: user.name,
        onPasswordReset: onRefresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple[800],
          child: Text(
            user.name[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Text(
              user.role.toString().split('.').last.toUpperCase(),
              style: TextStyle(
                color: user.role == UserRole.admin ? Colors.blue : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (user.createdAt != null)
              Text(
                'Joined: ${user.createdAt!.toString().split(' ')[0]}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'reset_password',
              child: Text('Reset Password'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
          onSelected: (value) {
            if (value == 'reset_password') {
              _showResetPasswordDialog(context);
            } else if (value == 'delete') {
              _showDeleteDialog(context);
            }
          },
        ),
      ),
    );
  }
}
