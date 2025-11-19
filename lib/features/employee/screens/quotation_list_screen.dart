//lib/features/employee/screens/quotation_list_screen.dart
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../../core/services/quotation_service.dart';
import '../../../../core/models/quotation_model.dart';
import './quotation_form_screen.dart';

class QuotationListScreen extends StatefulWidget {
  final bool isAdmin;

  const QuotationListScreen({required this.isAdmin, Key? key})
    : super(key: key);

  @override
  _QuotationListScreenState createState() => _QuotationListScreenState();
}

class _QuotationListScreenState extends State<QuotationListScreen> {
  final QuotationService _quotationService = QuotationService();
  final Connectivity _connectivity = Connectivity();
  List<Quotation> _quotations = [];
  bool _isLoading = true;
  String _error = '';
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _loadQuotations();
  }

  Future<void> _checkConnectivity() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      setState(() {
        _isOnline = connectivityResult != ConnectivityResult.none;
      });
    } catch (e) {
      setState(() {
        _isOnline = false;
      });
    }
  }

  Future<void> _loadQuotations() async {
    try {
      await _checkConnectivity();

      if (!_isOnline) {
        setState(() {
          _error = 'Please connect to the internet to view quotations';
          _isLoading = false;
        });
        return;
      }

      List<Quotation> quotations;

      if (widget.isAdmin) {
        quotations = await _quotationService.getAllQuotations();
      } else {
        quotations = await _quotationService.getMyQuotations();
      }

      setState(() {
        _quotations = quotations;
        _isLoading = false;
        _error = '';
      });
    } catch (e) {
      setState(() {
        _error = _getFriendlyErrorMessage(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _downloadQuotation(Quotation quotation) async {
    try {
      await _checkConnectivity();

      if (!_isOnline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please connect to the internet to download quotations',
            ),
          ),
        );
        return;
      }

      final token = await _quotationService.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Use the service method to get download URL
      final downloadUrl = _quotationService.getPdfDownloadUrl(
        quotation.filePath,
      );

      final response = await http.get(
        Uri.parse(downloadUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/quotation_${quotation.id}.pdf');
        await file.writeAsBytes(response.bodyBytes);
        OpenFile.open(file.path);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quotation downloaded successfully')),
        );
      } else {
        throw Exception('Failed to download quotation: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_getFriendlyErrorMessage(e))));
    }
  }

  Future<void> _deleteQuotation(String id) async {
    try {
      await _checkConnectivity();

      if (!_isOnline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please connect to the internet to delete quotations',
            ),
          ),
        );
        return;
      }

      await _quotationService.deleteQuotation(id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation deleted successfully')),
      );

      _loadQuotations(); // Reload the list
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_getFriendlyErrorMessage(e))));
    }
  }

  String _getFriendlyErrorMessage(dynamic error) {
    final errorString = error.toString();

    // Handle connectivity issues
    if (errorString.contains('SocketException') ||
        errorString.contains('Network is unreachable') ||
        errorString.contains('Failed host lookup')) {
      return 'Please check your internet connection and try again';
    }

    // Handle API key or authentication issues
    if (errorString.contains('401') || errorString.contains('unauthorized')) {
      return 'Authentication failed. Please log in again';
    }

    // Handle permission denied errors (403)
    if (errorString.contains('403') ||
        errorString.contains('permission denied') ||
        errorString.contains('failed to fetch quotations')) {
      return 'Please contact your admin to grant access to quotations';
    }

    // Handle server errors
    if (errorString.contains('500') || errorString.contains('server error')) {
      return 'Server is temporarily unavailable. Please try again later';
    }

    // Handle timeout errors
    if (errorString.contains('Timeout') || errorString.contains('timed out')) {
      return 'Request timed out. Please check your connection and try again';
    }

    // Handle file not found errors
    if (errorString.contains('404') || errorString.contains('not found')) {
      return 'Quotation file not found';
    }

    // Generic error message for other cases
    return 'An error occurred. Please try again';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'All Quotations' : 'My Quotations'),
        actions: [
          // Show connectivity status indicator
          Icon(
            _isOnline ? Icons.wifi : Icons.wifi_off,
            color: _isOnline ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQuotations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isOnline ? Icons.error_outline : Icons.wifi_off,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    if (!_isOnline || _error.contains('contact your admin'))
                      ElevatedButton(
                        onPressed: _loadQuotations,
                        child: const Text('Retry'),
                      ),
                  ],
                ),
              ),
            )
          : _quotations.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No quotations found', style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _quotations.length,
              itemBuilder: (context, index) {
                final quotation = _quotations[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Image.asset(
                      quotation.systemTypeImage,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.solar_power, size: 40);
                      },
                    ),
                    title: Text(quotation.customerName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(quotation.customerMobile),
                        Text(
                          '${quotation.capacity} KW - ${quotation.systemType}',
                        ),
                        Text('₹${quotation.totalAmount.toStringAsFixed(2)}'),
                        Text('Created: ${_formatDate(quotation.createdAt)}'),
                        if (widget.isAdmin && quotation.employeeName != null)
                          Text('By: ${quotation.employeeName}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () => _downloadQuotation(quotation),
                          tooltip: 'Download quotation',
                        ),
                        if (widget.isAdmin)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _showDeleteDialog(quotation.id),
                            tooltip: 'Delete quotation',
                          ),
                      ],
                    ),
                    onTap: () => _downloadQuotation(quotation),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (!_isOnline) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Please connect to the internet to create new quotations',
                ),
              ),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => QuotationFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDeleteDialog(String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Quotation'),
          content: const Text(
            'Are you sure you want to delete this quotation?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteQuotation(id);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
