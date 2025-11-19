// lib/features/employee/screens/stage_update_form.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/models/project_model.dart';
import 'package:solar_radian/core/services/project_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';

class StageUpdateForm extends StatefulWidget {
  final ProjectStageModel stage;
  final int projectId;

  const StageUpdateForm({
    super.key,
    required this.stage,
    required this.projectId,
  });

  @override
  _StageUpdateFormState createState() => _StageUpdateFormState();
}

class _StageUpdateFormState extends State<StageUpdateForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isCompleted = false;
  String? _notes;
  double? _amount;
  String? _receivedBy;
  String? _surveyEmployee;
  DateTime? _deliveryDate;
  String? _deliveryEmployee;
  DateTime? _installationStartDate;
  DateTime? _installationEndDate;
  DateTime? _inspectionDate;
  String? _inspectionBy;
  String? _utilityProvider;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _receivedByController = TextEditingController();
  final TextEditingController _surveyEmployeeController =
      TextEditingController();
  final TextEditingController _deliveryEmployeeController =
      TextEditingController();
  final TextEditingController _inspectionByController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.stage.isCompleted;
    _notes = widget.stage.notes;
    _amount = widget.stage.amount;
    _receivedBy = widget.stage.receivedBy;
    _surveyEmployee = widget.stage.surveyEmployee;
    _deliveryDate = widget.stage.deliveryDate;
    _deliveryEmployee = widget.stage.deliveryEmployee;
    _installationStartDate = widget.stage.installationStartDate;
    _installationEndDate = widget.stage.installationEndDate;
    _inspectionDate = widget.stage.inspectionDate;
    _inspectionBy = widget.stage.inspectionBy;

    // ✅ INITIALIZE UTILITY PROVIDER FROM INSPECTION_BY (for stage 3)
    if (widget.stage.order == 3 && widget.stage.inspectionBy != null) {
      _utilityProvider = widget.stage.inspectionBy;
    }

    // Initialize controllers with current values
    _amountController.text = _amount?.toString() ?? '';
    _receivedByController.text = _receivedBy ?? '';
    _surveyEmployeeController.text = _surveyEmployee ?? '';
    _deliveryEmployeeController.text = _deliveryEmployee ?? '';
    _inspectionByController.text = _inspectionBy ?? '';
    _notesController.text = _notes ?? '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _receivedByController.dispose();
    _surveyEmployeeController.dispose();
    _deliveryEmployeeController.dispose();
    _inspectionByController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final token = context.read<AuthProvider>().authToken;
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication token not found')),
        );
        return;
      }

      // Prepare data for API
      final Map<String, dynamic> data = {'is_completed': _isCompleted};

      // ✅ ADD UTILITY PROVIDER FOR STAGE 3
      if (widget.stage.order == 3 &&
          _utilityProvider != null &&
          _utilityProvider!.isNotEmpty) {
        data['utility_provider'] = _utilityProvider;
      }

      // Add optional fields only if they have values
      if (_notes != null && _notes!.isNotEmpty) data['notes'] = _notes;
      if (_amount != null) data['amount'] = _amount;
      if (_receivedBy != null && _receivedBy!.isNotEmpty)
        data['received_by'] = _receivedBy;
      if (_surveyEmployee != null && _surveyEmployee!.isNotEmpty)
        data['survey_employee'] = _surveyEmployee;
      if (_deliveryDate != null)
        data['delivery_date'] = _formatDate(_deliveryDate!);
      if (_deliveryEmployee != null && _deliveryEmployee!.isNotEmpty)
        data['delivery_employee'] = _deliveryEmployee;
      if (_installationStartDate != null)
        data['installation_start_date'] = _formatDate(_installationStartDate!);
      if (_installationEndDate != null)
        data['installation_end_date'] = _formatDate(_installationEndDate!);
      if (_inspectionDate != null)
        data['inspection_date'] = _formatDate(_inspectionDate!);
      if (_inspectionBy != null && _inspectionBy!.isNotEmpty)
        data['inspection_by'] = _inspectionBy;

      print('Submitting data: $data');

      try {
        final result = await ProjectService().updateProjectStage(
          widget.projectId,
          widget.stage.id,
          data,
          token,
        );

        if (mounted) {
          // ✅ PROPERLY HANDLE THE RESPONSE
          if (result['success'] == true) {
            Navigator.pop(context, true);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result['message'] ?? 'Stage updated successfully',
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'Failed to update stage'),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          // Check if it's a network error and show friendly message
          if (_isNetworkError(e)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'No internet connection. Please connect to update this stage.',
                ),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 3),
              ),
            );
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error updating stage: $e')));
          }
        }
      }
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

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Widget _buildFormFields() {
    switch (widget.stage.order) {
      case 1: // 15% Advance Payment
      case 5: // 80% Payment
      case 9: // 5% Final Payment
        return Column(
          children: [
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (_isCompleted && (value == null || value.isEmpty)) {
                  return 'Amount is required for payment stages';
                }
                return null;
              },
              onSaved: (value) {
                if (value != null && value.isNotEmpty) {
                  _amount = double.tryParse(value);
                } else {
                  _amount = null;
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _receivedByController,
              decoration: const InputDecoration(labelText: 'Received By'),
              validator: (value) {
                if (_isCompleted && (value == null || value.isEmpty)) {
                  return 'Receiver name is required for payment stages';
                }
                return null;
              },
              onSaved: (value) => _receivedBy = value,
            ),
          ],
        );

      case 3: // Registration - Utility Provider
        return Column(
          children: [
            DropdownButtonFormField<String>(
              value: _utilityProvider,
              decoration: const InputDecoration(
                labelText: 'Utility Provider *',
                border: OutlineInputBorder(),
                hintText: 'Select utility provider for registration',
              ),
              items: ['BRPL', 'BYPL', 'TATA', 'Other']
                  .map(
                    (provider) => DropdownMenuItem(
                      value: provider,
                      child: Text(provider),
                    ),
                  )
                  .toList(),
              validator: (value) {
                if (_isCompleted && (value == null || value.isEmpty)) {
                  return 'Utility provider is required for Registration stage';
                }
                return null;
              },
              onChanged: (value) => setState(() => _utilityProvider = value),
              onSaved: (value) => _utilityProvider = value,
            ),
            const SizedBox(height: 16),
          ],
        );

      case 4: // Site Survey
        return TextFormField(
          controller: _surveyEmployeeController,
          decoration: const InputDecoration(labelText: 'Survey Employee'),
          onSaved: (value) => _surveyEmployee = value,
        );

      case 6: // Material Delivered
        return Column(
          children: [
            ListTile(
              title: Text(
                _deliveryDate == null
                    ? 'Select Delivery Date'
                    : 'Delivery Date: ${DateFormat.yMd().format(_deliveryDate!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() => _deliveryDate = date);
                }
              },
            ),
            TextFormField(
              controller: _deliveryEmployeeController,
              decoration: const InputDecoration(labelText: 'Delivery Employee'),
              onSaved: (value) => _deliveryEmployee = value,
            ),
          ],
        );

      case 7: // Installation
        return Column(
          children: [
            ListTile(
              title: Text(
                _installationStartDate == null
                    ? 'Select Start Date'
                    : 'Start Date: ${DateFormat.yMd().format(_installationStartDate!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() => _installationStartDate = date);
                }
              },
            ),
            ListTile(
              title: Text(
                _installationEndDate == null
                    ? 'Select End Date'
                    : 'End Date: ${DateFormat.yMd().format(_installationEndDate!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() => _installationEndDate = date);
                }
              },
            ),
          ],
        );

      case 8: // Inspection
        return Column(
          children: [
            ListTile(
              title: Text(
                _inspectionDate == null
                    ? 'Select Inspection Date'
                    : 'Inspection Date: ${DateFormat.yMd().format(_inspectionDate!)}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() => _inspectionDate = date);
                }
              },
            ),
            TextFormField(
              controller: _inspectionByController,
              decoration: const InputDecoration(labelText: 'Inspected By'),
              onSaved: (value) => _inspectionBy = value,
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          true, // 👈 ensures screen rises when keyboard appears
      backgroundColor: Colors.transparent, // keeps your original background
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 40, // 👈 added extra top padding (adjust if needed)
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update ${widget.stage.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),

                // Stage-specific fields
                _buildFormFields(),

                const SizedBox(height: 16),

                // Notes field
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                  maxLines: 3,
                  onSaved: (value) => _notes = value,
                ),

                const SizedBox(height: 16),

                // Completion checkbox
                CheckboxListTile(
                  title: const Text('Mark as completed'),
                  value: _isCompleted,
                  onChanged: (value) =>
                      setState(() => _isCompleted = value ?? false),
                ),

                const SizedBox(height: 16),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text('Update Stage'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
