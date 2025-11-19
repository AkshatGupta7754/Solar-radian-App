//lib/features/employee/quotation_form_screen.dart
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import '../../../../core/services/quotation_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/image_utils.dart';

class QuotationFormScreen extends StatefulWidget {
  const QuotationFormScreen({Key? key}) : super(key: key);

  @override
  _QuotationFormScreenState createState() => _QuotationFormScreenState();
}

class _QuotationFormScreenState extends State<QuotationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final QuotationService _quotationService = QuotationService();

  // Form fields - UPDATED WITH NEW FIELDS
  String _name = '';
  String _mobile = '';
  String _state = 'Delhi';
  String _quoteFor = 'RESIDENTIAL';
  String _systemType = 'On-Grid';
  double _capacity = 0;
  double _rate = 0;
  String _maintenance = '1 Year';
  String _tataKit = 'No';
  String _battery = 'VRLA';
  String _stateSubsidy = 'No';
  String _centralSubsidy = 'No';
  int _hour = 2;

  bool _isLoading = false;
  bool _showBatteryFields = false;

  // Get the current system type image
  String get _currentSystemImage {
    switch (_systemType) {
      case 'On-Grid':
        return ImageUtils.solarimg;
      case 'Off-Grid':
        return ImageUtils.offgridsolar;
      case 'Hybrid':
        return ImageUtils.hybrid;
      default:
        return ImageUtils.solarimg;
    }
  }

  @override
  void initState() {
    super.initState();
    _updateBatteryFieldsVisibility();
  }

  void _updateBatteryFieldsVisibility() {
    setState(() {
      _showBatteryFields = _systemType != 'On-Grid';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generate Quotation')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // System Type Image Preview
                    Center(
                      child: Image.asset(
                        _currentSystemImage,
                        width: 150,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Customer Name
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'Customer Name',
                      ),
                      onSaved: (value) => _name = value!,
                    ),
                    const SizedBox(height: 16),

                    // Mobile Number
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'Mobile Number',
                      ),
                      onSaved: (value) => _mobile = value!,
                    ),
                    const SizedBox(height: 16),

                    // State
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
                      value: _state,
                      items: ['Delhi', 'UP']
                          .map(
                            (state) => DropdownMenuItem(
                              value: state,
                              child: Text(state),
                            ),
                          )
                          .toList(),
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'State',
                      ),
                      onChanged: (value) => setState(() => _state = value!),
                    ),
                    const SizedBox(height: 16),

                    // Quote For
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Quote For',
                        border: OutlineInputBorder(),
                      ),
                      value: _quoteFor,
                      items: ['RESIDENTIAL', 'COMMERCIAL', 'RWA']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'Quote For',
                      ),
                      onChanged: (value) => setState(() => _quoteFor = value!),
                    ),
                    const SizedBox(height: 16),

                    // System Type
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'System Type',
                        border: OutlineInputBorder(),
                      ),
                      value: _systemType,
                      items: ['On-Grid', 'Off-Grid', 'Hybrid']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'System Type',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _systemType = value!;
                          _updateBatteryFieldsVisibility();
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Solar Capacity
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Solar Capacity (kW)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => Validators.validateRequired(
                        value,
                        fieldName: 'Capacity',
                      ),
                      onSaved: (value) => _capacity = double.parse(value!),
                    ),
                    const SizedBox(height: 16),

                    // Rate per KW
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Rate per KW (₹)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                          Validators.validateRequired(value, fieldName: 'Rate'),
                      onSaved: (value) => _rate = double.parse(value!),
                    ),
                    const SizedBox(height: 16),

                    // Maintenance Period
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Maintenance Period',
                        border: OutlineInputBorder(),
                      ),
                      value: _maintenance,
                      items: ['1 Year', '2 Years', '3 Years', '5 Years']
                          .map(
                            (period) => DropdownMenuItem(
                              value: period,
                              child: Text(period),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _maintenance = value!),
                    ),
                    const SizedBox(height: 16),

                    // Tata Kit
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'TATA Kit',
                        border: OutlineInputBorder(),
                      ),
                      value: _tataKit,
                      items: ['Yes', 'No']
                          .map(
                            (kit) =>
                                DropdownMenuItem(value: kit, child: Text(kit)),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _tataKit = value!),
                    ),
                    const SizedBox(height: 16),

                    // State Subsidy
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'State Subsidy',
                        border: OutlineInputBorder(),
                      ),
                      value: _stateSubsidy,
                      items: ['Yes', 'No']
                          .map(
                            (subsidy) => DropdownMenuItem(
                              value: subsidy,
                              child: Text(subsidy),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _stateSubsidy = value!),
                    ),
                    const SizedBox(height: 16),

                    // Central Subsidy
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Central Subsidy',
                        border: OutlineInputBorder(),
                      ),
                      value: _centralSubsidy,
                      items: ['Yes', 'No']
                          .map(
                            (subsidy) => DropdownMenuItem(
                              value: subsidy,
                              child: Text(subsidy),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _centralSubsidy = value!),
                    ),
                    const SizedBox(height: 16),

                    // Battery Fields (Conditional)
                    if (_showBatteryFields) ...[
                      // Battery Type
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Battery Type',
                          border: OutlineInputBorder(),
                        ),
                        value: _battery,
                        items: ['VRLA', 'Li-Ion']
                            .map(
                              (battery) => DropdownMenuItem(
                                value: battery,
                                child: Text(battery),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _battery = value!),
                      ),
                      const SizedBox(height: 16),

                      // Battery Backup Hours
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(
                          labelText: 'Battery Backup Hours',
                          border: OutlineInputBorder(),
                        ),
                        value: _hour,
                        items: List.generate(8, (index) => index + 1)
                            .map(
                              (hour) => DropdownMenuItem(
                                value: hour,
                                child: Text('$hour hours'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _hour = value!),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Generate Button
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Generate PDF Quotation'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
      });

      try {
        // Prepare data for API - UPDATED WITH NEW FIELDS
        Map<String, dynamic> formData = {
          'name': _name,
          'mobile': _mobile,
          'state': _state,
          'quoteFor': _quoteFor,
          'systemType': _systemType,
          'capacity': _capacity,
          'rate': _rate,
          'maintenance': _maintenance,
          'tataKit': _tataKit,
          'statesubsidy': _stateSubsidy,
          'centralsubsidy': _centralSubsidy,
        };

        // Add battery fields only if needed
        if (_showBatteryFields) {
          formData['battery'] = _battery;
          formData['hour'] = _hour;
        }

        final response = await _quotationService.generateQuotation(formData);

        // Download and open the PDF
        if (response['pdf_base64'] != null) {
          final bytes = base64.decode(response['pdf_base64']);
          final dir = await getTemporaryDirectory();
          final file = File(
            '${dir.path}/quotation_${DateTime.now().millisecondsSinceEpoch}.pdf',
          );
          await file.writeAsBytes(bytes);
          OpenFile.open(file.path);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quotation generated successfully!')),
        );

        // Navigate back or clear form
        _formKey.currentState!.reset();
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
