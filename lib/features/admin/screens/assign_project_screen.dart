//lib/features/admin/screens/assign_project_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:solar_radian/features/shared/providers/admin_provider.dart'; // ← Add this import

class AssignProjectScreen extends StatefulWidget {
  const AssignProjectScreen({super.key});

  @override
  State<AssignProjectScreen> createState() => _AssignProjectScreenState();
}

class _AssignProjectScreenState extends State<AssignProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _projectNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _totalValueController = TextEditingController();

  String? _selectedCustomerCustomId;
  String? _selectedEmployeeCustomId;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomerCustomId == null ||
        _selectedEmployeeCustomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select both customer and employee"),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final auth = context.read<AuthProvider>();
      final adminProvider = context.read<AdminProvider>();

      final success = await adminProvider.createProject(
        token: auth.authToken!,
        name: _projectNameController.text,
        description: _descriptionController.text,
        employeeCustomId: _selectedEmployeeCustomId!,
        customerCustomId: _selectedCustomerCustomId!,
        totalValue: double.parse(_totalValueController.text),
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Project created successfully")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to create project")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to create project: $e")));
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Create New Project")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _projectNameController,
                decoration: const InputDecoration(labelText: "Project Name"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 3,
              ),

              // Customer Dropdown
              DropdownButtonFormField<String>(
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
                decoration: const InputDecoration(labelText: "Select Customer"),
                validator: (value) => value == null ? "Required" : null,
              ),

              // Employee Dropdown
              DropdownButtonFormField<String>(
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
                decoration: const InputDecoration(labelText: "Select Employee"),
                validator: (value) => value == null ? "Required" : null,
              ),

              TextFormField(
                controller: _totalValueController,
                decoration: const InputDecoration(labelText: "Total Value (₹)"),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 20),

              isSubmitting
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit,
                      child: const Text("Create Project"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
