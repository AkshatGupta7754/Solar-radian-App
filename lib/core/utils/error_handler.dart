// lib/core/utils/error_handler.dart
import 'dart:convert';

class ErrorHandler {
  static String getAuthErrorMessage(dynamic error) {
    if (error is String) return error;

    if (error is Map<String, dynamic>) {
      if (error['message'] != null) return error['message'];

      if (error['errors'] != null) {
        final errors = error['errors'];
        if (errors['email'] != null) return errors['email'][0];
        if (errors['password'] != null) return errors['password'][0];
        if (errors['token'] != null) return errors['token'][0];
      }
    }

    return 'An unexpected error occurred. Please try again.';
  }

  static String getNetworkErrorMessage(dynamic error) {
    if (error.toString().contains('SocketException') ||
        error.toString().contains('Network is unreachable')) {
      return 'No internet connection. Please check your network settings.';
    } else if (error.toString().contains('TimeoutException')) {
      return 'Request timed out. Please try again.';
    } else if (error.toString().contains('HandshakeException')) {
      return 'Secure connection failed. Please try again.';
    }

    return 'Network error occurred. Please try again.';
  }

  static Map<String, dynamic> parseApiError(String responseBody) {
    try {
      return jsonDecode(responseBody);
    } catch (e) {
      return {'message': 'Invalid server response'};
    }
  }
}
