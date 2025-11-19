// lib/features/admin/screens/project_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:solar_radian/core/models/project_model.dart';

class ProjectDetailScreen extends StatelessWidget {
  final ProjectModel project;

  const ProjectDetailScreen({super.key, required this.project});

  String getStatusText(int progress) {
    if (progress == 100) return "Completed";
    if (progress > 0) return "In Progress";
    return "Pending";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildDetailRow("Project Name", project.name),
              const SizedBox(height: 10),
              _buildDetailRow("Project ID", project.id.toString()),
              _buildDetailRow(
                "Project Custom ID",
                project.customId,
              ), // NEW: Show custom ID
              const SizedBox(height: 10),
              _buildDetailRow(
                "Assigned Employee ID",
                project.assignedTo.toString(),
              ),
              if (project.assignedUserCustomId !=
                  null) // NEW: Show assigned user custom ID
                _buildDetailRow(
                  "Assigned Employee Custom ID",
                  project.assignedUserCustomId!,
                ),
              const SizedBox(height: 10),
              _buildDetailRow("Customer ID", project.customerId.toString()),
              if (project.customerCustomId !=
                  null) // NEW: Show customer custom ID
                _buildDetailRow(
                  "Customer Custom ID",
                  project.customerCustomId!,
                ),
              const SizedBox(height: 10),
              _buildDetailRow("Status", getStatusText(project.progress)),
              const SizedBox(height: 10),
              _buildDetailRow(
                "Description",
                project.description.isNotEmpty ? project.description : "N/A",
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                "Total Value",
                "₹${project.totalValue.toStringAsFixed(2)}",
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                "Advance Payment",
                "₹${project.advancePayment.toStringAsFixed(2)}",
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                "Main Payment",
                "₹${project.mainPayment.toStringAsFixed(2)}",
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                "Final Payment",
                "₹${project.finalPayment.toStringAsFixed(2)}",
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to edit screen or assign employee
                },
                icon: const Icon(Icons.edit),
                label: const Text("Edit Project"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            "$title:",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.teal,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(value, style: const TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}
