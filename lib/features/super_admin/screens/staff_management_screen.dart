// lib/features/super_admin/screens/staff_management_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/services/super_admin_service.dart';
import 'package:solar_radian/core/models/user_model.dart';
import 'package:solar_radian/features/super_admin/widgets/user_list_item_card.dart';
import 'package:solar_radian/features/super_admin/widgets/add_user_dialog_card.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  List<UserModel> _staffUsers = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadStaffUsers();
  }

  Future<void> _loadStaffUsers() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _isOffline = false;
      });

      // Get token from AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.authToken;

      if (token == null) {
        throw Exception('Not authenticated');
      }

      final users = await SuperAdminService.getStaffUsers(token);
      setState(() {
        _staffUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        // Check if it's a network-related error
        if (_isNetworkError(e)) {
          _isOffline = true;
          _errorMessage = null;
        } else {
          _errorMessage = e.toString();
          _isOffline = false;
        }
        _isLoading = false;
      });
    }
  }

  bool _isNetworkError(dynamic error) {
    final errorString = error.toString();
    return errorString.contains('SocketException') ||
        errorString.contains('Connection failed') ||
        errorString.contains('Network is unreachable') ||
        errorString.contains('timed out') ||
        errorString.contains('Connection closed') ||
        errorString.contains('No route to host') ||
        errorString.contains('Handshake error');
  }

  void _showAddUserDialog() {
    // Prevent adding users when offline
    if (_isOffline) {
      _showOfflineMessage();
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AddUserDialog(onUserAdded: _loadStaffUsers),
    );
  }

  void _showOfflineMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Please connect to the internet to add new staff members',
        ),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
        backgroundColor: Colors.purple[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStaffUsers,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddUserDialog,
        child: const Icon(Icons.person_add),
        backgroundColor: _isOffline ? Colors.grey : Colors.purple[800],
      ),
    );
  }

  Widget _buildBody() {
    // Show offline UI first if we're offline
    if (_isOffline) {
      return _buildOfflineUI();
    }

    // Your existing logic remains unchanged below
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: $_errorMessage',
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadStaffUsers,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Staff Members (${_staffUsers.length})',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: _staffUsers.isEmpty
              ? const Center(child: Text('No staff members found'))
              : ListView.builder(
                  itemCount: _staffUsers.length,
                  itemBuilder: (context, index) {
                    final user = _staffUsers[index];
                    return UserListItem(user: user, onRefresh: _loadStaffUsers);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOfflineUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No Internet Connection',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Please connect to the internet to view and manage staff members',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadStaffUsers,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry Connection'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple[800],
            ),
          ),
        ],
      ),
    );
  }
}
