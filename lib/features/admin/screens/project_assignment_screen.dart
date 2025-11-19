// lib/features/admin/screens/project_assignment_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/shared/providers/admin_provider.dart';

class ProjectAssignmentScreen extends StatefulWidget {
  const ProjectAssignmentScreen({super.key});

  @override
  State<ProjectAssignmentScreen> createState() =>
      _ProjectAssignmentScreenState();
}

class _ProjectAssignmentScreenState extends State<ProjectAssignmentScreen> {
  String? _selectedCustomerCustomId;
  String? _selectedEmployeeCustomId;
  String? _selectedProjectCustomId;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadResources();
    });
  }

  void _loadResources() {
    final auth = context.read<AuthProvider>();
    final adminProvider = context.read<AdminProvider>();

    if (auth.authToken != null) {
      adminProvider.loadAssignmentResources(auth.authToken!);
    }
  }

  Future<void> _assignProject() async {
    if (_selectedCustomerCustomId == null ||
        _selectedEmployeeCustomId == null ||
        _selectedProjectCustomId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select all fields")));
      return;
    }

    try {
      final auth = context.read<AuthProvider>();
      final adminProvider = context.read<AdminProvider>();

      final success = await adminProvider.assignProject(
        token: auth.authToken!,
        projectCustomId: _selectedProjectCustomId!,
        employeeCustomId: _selectedEmployeeCustomId!,
        customerCustomId: _selectedCustomerCustomId!,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Project assigned successfully")),
        );
        // Clear selections
        setState(() {
          _selectedCustomerCustomId = null;
          _selectedEmployeeCustomId = null;
          _selectedProjectCustomId = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to assign project")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to assign project: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Assign Project")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Project Dropdown
            Container(
              margin: const EdgeInsets.only(bottom: 20.0),
              child: DropdownButtonFormField<String>(
                value: _selectedProjectCustomId,
                items: adminProvider.projects.map((project) {
                  return DropdownMenuItem(
                    value: project['custom_id'].toString(),
                    child: Text('${project['custom_id']} - ${project['name']}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedProjectCustomId = value;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Select Project",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                isExpanded: true,
              ),
            ),

            // Customer Dropdown
            Container(
              margin: const EdgeInsets.only(bottom: 20.0),
              child: DropdownButtonFormField<String>(
                value: _selectedCustomerCustomId,
                items: adminProvider.customers.map((customer) {
                  return DropdownMenuItem(
                    value: customer['custom_id'].toString(),
                    child: Text(
                      '${customer['custom_id']} - ${customer['name']}',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCustomerCustomId = value;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Select Customer",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                isExpanded: true,
              ),
            ),

            // Employee Dropdown
            Container(
              margin: const EdgeInsets.only(bottom: 30.0),
              child: DropdownButtonFormField<String>(
                value: _selectedEmployeeCustomId,
                items: adminProvider.employees.map((employee) {
                  return DropdownMenuItem(
                    value: employee['custom_id'].toString(),
                    child: Text(
                      '${employee['custom_id']} - ${employee['name']}',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEmployeeCustomId = value;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Select Employee",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                isExpanded: true,
              ),
            ),

            // Assign Button
            SizedBox(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton(
                onPressed: _assignProject,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: const Text(
                  "Assign Project",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
