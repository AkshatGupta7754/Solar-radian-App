import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../../data/local_storage.dart';
import '../models/quotation_model.dart';

class QuotationService {
  final LocalStorage _localStorage = LocalStorage();

  Future<String?> getToken() async {
    return await _localStorage.getToken();
  }

  Future<Map<String, dynamic>> generateQuotation(
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await http.post(
        Uri.parse(ApiConfig.generateQuotation),
        headers: ApiConfig.headers(token: token),
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 422) {
        // Validation errors
        final errorData = json.decode(response.body);
        throw Exception('Validation failed: ${errorData['errors']}');
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        throw Exception(
          'Failed to generate quotation: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  Future<List<Quotation>> getMyQuotations() async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.myQuotations),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return (data['quotations'] as List)
              .map((json) => Quotation.fromJson(json))
              .toList();
        } else {
          throw Exception('Failed to fetch quotations: ${data['message']}');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to fetch quotations: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  Future<List<Quotation>> getAllQuotations() async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.allQuotations),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return (data['quotations'] as List)
              .map((json) => Quotation.fromJson(json))
              .toList();
        } else {
          throw Exception('Failed to fetch quotations: ${data['message']}');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Access denied. You do not have permission to view all quotations.',
        );
      } else {
        throw Exception('Failed to fetch quotations: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  Future<Quotation> getQuotationById(String id) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.getQuotation(id)),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return Quotation.fromJson(data['quotation']);
        } else {
          throw Exception('Failed to fetch quotation: ${data['message']}');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Quotation not found.');
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to fetch quotation: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  Future<void> deleteQuotation(String id) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await http.delete(
        Uri.parse(ApiConfig.deleteQuotation(id)),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] != true) {
          throw Exception('Failed to delete quotation: ${data['message']}');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Quotation not found.');
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Access denied. You do not have permission to delete this quotation.',
        );
      } else {
        throw Exception('Failed to delete quotation: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  Future<String> downloadQuotationPdf(String filePath) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      // Note: Adjust the URL based on your Laravel storage configuration
      final downloadUrl = 'https://app.solarradian.com/storage/$filePath';

      final response = await http.get(
        Uri.parse(downloadUrl),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        return response.body;
      } else if (response.statusCode == 404) {
        throw Exception('PDF file not found.');
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception('Failed to download PDF: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception(
          'Network error: Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  // Helper method to get PDF download URL
  String getPdfDownloadUrl(String filePath) {
    return 'https://app.solarradian.com/storage/$filePath';
  }
}
