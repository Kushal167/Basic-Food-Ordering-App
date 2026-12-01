// if API request fails this file handles it (handles error).

import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String getErrorMessages(dynamic error) {
    if (error is! DioException) {
      return 'An unexpected error occured. Please try again.';
    }

    switch (error.type) {
      /// Timeout related case
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond. Please check your connection.';

      /// Connection Error case
      case DioExceptionType.connectionError:
        return ' Cannot connect to the server. Please verify server URL and wi-Fi.';

      /// server returned HTTP response but status code is considered unsucessful case
      case DioExceptionType.badResponse:
        final response = error.response;
        if (response != null && response.data != null) {
          if (response.data is Map && response.data['message'] != null) {
            return response.data['message'].toString();
          }
        }
        return 'Server error (${response?.statusCode ?? 'Unknown'}). Please try again.';

      /// HTTP request cancelled case
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      default:
        return 'Something went wrong. Please try again later.';
    }
  }
}
