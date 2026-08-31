import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../errors/failures.dart';

/// Centralized utility to extract clean, concise, human-readable error messages
/// from backend responses, Dio exceptions, Firebase exceptions, and general errors.
class ErrorExtractor {
  const ErrorExtractor._();

  /// Extracts the most descriptive and user-friendly error message from any error object.
  static String extract(dynamic error) {
    if (error == null) return 'An unexpected error occurred';

    // 1. Handle DioException from network/backend
    if (error is DioException) {
      return _extractFromDio(error);
    }

    // 2. Handle FirebaseAuthException
    if (error is FirebaseAuthException) {
      return _extractFromFirebaseAuth(error);
    }

    // 3. Handle Failure domain entities
    if (error is Failure) {
      return error.message;
    }

    // 4. Handle String messages (strip out raw Dio debug strings if present)
    if (error is String) {
      return _sanitizeString(error);
    }

    // 5. Handle standard Exception
    if (error is Exception) {
      final str = error.toString();
      final cleaned = str.startsWith('Exception: ') ? str.substring(11) : str;
      return _sanitizeString(cleaned);
    }

    return _sanitizeString(error.toString());
  }

  static String _extractFromDio(DioException err) {
    final response = err.response;
    final statusCode = response?.statusCode;

    // Check response body payload from backend
    if (response?.data != null) {
      final data = response!.data;
      if (data is Map) {
        // Look for common backend error keys
        final message = data['message'] ?? data['error'] ?? data['msg'] ?? data['detail'];
        if (message != null) {
          if (message is List && message.isNotEmpty) {
            return message.first.toString();
          }
          final msgStr = message.toString().trim();
          if (msgStr.isNotEmpty && !_isRawHtmlOrDebug(msgStr)) {
            return msgStr;
          }
        }
      } else if (data is String) {
        final trimmed = data.trim();
        if (trimmed.isNotEmpty && !_isRawHtmlOrDebug(trimmed)) {
          return trimmed;
        }
      }
    }

    // Status code fallbacks
    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return 'Invalid request. Please verify your details.';
        case 401:
          return 'Unauthorized. Please sign in again.';
        case 403:
          return 'You do not have permission to perform this action.';
        case 404:
          return 'The requested resource was not found.';
        case 409:
          return 'Conflict detected. Please try again.';
        case 422:
          return 'Unable to process request. Please check your input.';
        case 429:
          return 'Too many requests. Please slow down and try again.';
        case 500:
          return 'Server encountered an error. Please try again shortly.';
        case 502:
        case 503:
        case 504:
          return 'Server is temporarily unavailable. Please try again later.';
      }
    }

    // Dio exception types
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'Unable to connect to server. Please check your internet connection.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'Security certificate error. Please try again later.';
      case DioExceptionType.badResponse:
        return 'Unexpected response from server.';
      case DioExceptionType.unknown:
      default:
        if (err.message != null && err.message!.contains('SocketException')) {
          return 'No internet connection detected.';
        }
        return 'Network error occurred. Please try again.';
    }
  }

  static String _extractFromFirebaseAuth(FirebaseAuthException err) {
    switch (err.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email using a different sign-in method.';
      case 'invalid-credential':
        return 'The authentication credentials were invalid or expired.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found for this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error occurred during sign-in. Please try again.';
      case 'popup-closed-by-user':
      case 'canceled':
        return 'Sign-in was cancelled.';
      default:
        final msg = err.message;
        if (msg != null && msg.isNotEmpty) return msg;
        return 'Authentication failed (${err.code}).';
    }
  }

  static String _sanitizeString(String text) {
    final trimmed = text.trim();
    if (_isRawHtmlOrDebug(trimmed)) {
      return 'Server error. Please try again shortly.';
    }
    return trimmed;
  }

  static bool _isRawHtmlOrDebug(String text) {
    if (text.contains('RequestOptions.validateStatus') ||
        text.contains('This exception was thrown because') ||
        text.contains('<!DOCTYPE html>') ||
        text.contains('<html') ||
        text.contains('ClientException:')) {
      return true;
    }
    return false;
  }
}
