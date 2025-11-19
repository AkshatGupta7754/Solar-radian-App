// lib/features/shared/widgets/project_progress_view.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/features/employee/screens/stage_update_form.dart';

class ProjectProgressView extends StatelessWidget {
  final ProjectModel project;

  const ProjectProgressView({super.key, required this.project});

  Widget _buildPaymentSummary() {
    final totalReceived =
        project.advancePayment + project.mainPayment + project.finalPayment;
    final balance = project.totalValue - totalReceived;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Payment Summary',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPaymentItem('15% Advance', project.advancePayment),
                _buildPaymentItem('80% Main', project.mainPayment),
                _buildPaymentItem('5% Final', project.finalPayment),
              ],
            ),
            const Divider(),
            Text('Total Received: ₹${totalReceived.toStringAsFixed(2)}'),
            Text(
              'Balance: ₹${balance.toStringAsFixed(2)}',
              style: TextStyle(
                color: balance > 0 ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentItem(String label, double amount) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStageCard(BuildContext context, ProjectStageModel stage) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: stage.isCompleted ? Colors.green : Colors.grey,
          child: Icon(
            stage.isCompleted ? Icons.check : Icons.radio_button_unchecked,
            color: Colors.white,
          ),
        ),
        title: Text(stage.name),
        subtitle: _buildStageSubtitle(stage),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _showStageUpdateDialog(context, stage),
        ),
        onTap: () => _showStageDetails(context, stage),
      ),
    );
  }

  Widget _buildStageSubtitle(ProjectStageModel stage) {
    if (!stage.isCompleted) return const Text('Pending');

    switch (stage.order) {
      case 1:
      case 5:
      case 9: // Payment stages
        return Text(
          'Amount: ₹${stage.amount} • Received by: ${stage.receivedBy}',
        );
      case 3: // Registration
        return Text('Provider: ${stage.inspectionBy}');
      case 4: // Site Survey
        return Text('Survey by: ${stage.surveyEmployee}');
      case 6: // Material Delivery
        return Text(
          'Delivered on: ${DateFormat.yMd().format(stage.deliveryDate!)}',
        );
      case 7: // Installation
        return Text(
          '${DateFormat.yMd().format(stage.installationStartDate!)} - ${DateFormat.yMd().format(stage.installationEndDate!)}',
        );
      case 8: // Inspection
        return Text(
          'Inspected by: ${stage.inspectionBy} on ${DateFormat.yMd().format(stage.inspectionDate!)}',
        );
      default:
        return const Text('Completed');
    }
  }

  void _showStageUpdateDialog(BuildContext context, ProjectStageModel stage) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          StageUpdateForm(stage: stage, projectId: project.id),
    );
  }

  void _showStageDetails(BuildContext context, ProjectStageModel stage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(stage.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (stage.isCompleted) ...[
                const Text(
                  'Status: Completed',
                  style: TextStyle(color: Colors.green),
                ),
                if (stage.completedAt != null)
                  Text(
                    'Completed on: ${DateFormat.yMd().add_jm().format(stage.completedAt!)}',
                  ),
              ] else
                const Text(
                  'Status: Pending',
                  style: TextStyle(color: Colors.orange),
                ),

              if (stage.notes != null) const SizedBox(height: 10),
              if (stage.notes != null) Text('Notes: ${stage.notes}'),

              // Stage-specific details
              if ([1, 5, 9].contains(stage.order) && stage.amount != null) ...[
                const SizedBox(height: 10),
                Text('Amount: ₹${stage.amount}'),
                if (stage.receivedBy != null)
                  Text('Received by: ${stage.receivedBy}'),
              ],

              if (stage.order == 3 && stage.inspectionBy != null) ...[
                const SizedBox(height: 10),
                Text('Utility Provider: ${stage.inspectionBy}'),
              ],

              if (stage.order == 4 && stage.surveyEmployee != null) ...[
                const SizedBox(height: 10),
                Text('Survey by: ${stage.surveyEmployee}'),
              ],

              if (stage.order == 6) ...[
                if (stage.deliveryDate != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Delivery Date: ${DateFormat.yMd().format(stage.deliveryDate!)}',
                  ),
                ],
                if (stage.deliveryEmployee != null) ...[
                  const SizedBox(height: 10),
                  Text('Delivered by: ${stage.deliveryEmployee}'),
                ],
              ],

              if (stage.order == 7) ...[
                if (stage.installationStartDate != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Start Date: ${DateFormat.yMd().format(stage.installationStartDate!)}',
                  ),
                ],
                if (stage.installationEndDate != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'End Date: ${DateFormat.yMd().format(stage.installationEndDate!)}',
                  ),
                ],
              ],

              if (stage.order == 8) ...[
                if (stage.inspectionDate != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Inspection Date: ${DateFormat.yMd().format(stage.inspectionDate!)}',
                  ),
                ],
                if (stage.inspectionBy != null) ...[
                  const SizedBox(height: 10),
                  Text('Inspected by: ${stage.inspectionBy}'),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(project.description),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: project.progress / 100,
                    backgroundColor: Colors.grey[300],
                    color: Colors.green,
                  ),
                  const SizedBox(height: 8),
                  Text('${project.progress}% Complete'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Payment summary
          _buildPaymentSummary(),

          const SizedBox(height: 16),

          // Project stages
          Text('Project Stages', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...project.stages
              .map((stage) => _buildStageCard(context, stage))
              .toList(),

          const SizedBox(height: 16),

          // Project updates
          if (project.updates.isNotEmpty) ...[
            Text(
              'Recent Updates',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...project.updates
                .take(5)
                .map(
                  (update) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      title: Text(update.updateText),
                      subtitle: Text(
                        DateFormat.yMd().add_jm().format(update.createdAt),
                      ),
                    ),
                  ),
                )
                .toList(),
          ],
        ],
      ),
    );
  }
}
