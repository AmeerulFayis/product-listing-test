import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final dynamic errors;

  ApiException({
    required this.message,
    this.statusCode = 500,
    this.errors,
  });

  factory ApiException.fromDioException(DioException e) {
    // Log common request information
    log("━━━━━━━━━━━━━━━━ API ERROR ━━━━━━━━━━━━━━━━");
    log("URL: ${e.requestOptions.uri}");
    log("METHOD: ${e.requestOptions.method}");
    log("REQUEST DATA: ${e.requestOptions.data}");
    log("ERROR TYPE: ${e.type}");

    if (e.error is SocketException) {
      log("ERROR: No internet connection");

      return ApiException(
        message: "No internet connection",
        statusCode: 503,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        log("ERROR: Connection timeout");

        return ApiException(
          message: "Connection timeout",
          statusCode: 408,
        );

      case DioExceptionType.connectionError:
        log("ERROR: No internet connection");

        return ApiException(
          message: "No internet connection",
          statusCode: 503,
        );

      case DioExceptionType.badResponse:
        final response = e.response;

        final statusCode = response?.statusCode ?? 500;

        final responseData = response?.data;

        log("STATUS CODE: $statusCode");
        log("RESPONSE: $responseData");

        String serverMessage = "Server error occurred";
        dynamic errors;

        if (responseData is Map) {
          serverMessage =
              responseData['message']?.toString() ??
                  "Server error occurred";

          errors = responseData['errors'];

          log("MESSAGE: $serverMessage");
          log("VALIDATION ERRORS: $errors");
        }

        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

        return ApiException(
          message: serverMessage,
          statusCode: statusCode,
          errors: errors,
        );

      case DioExceptionType.cancel:
        log("ERROR: Request cancelled");

        return ApiException(
          message: "Request cancelled",
          statusCode: 499,
        );

      default:
        log("ERROR: Something went wrong");
        log("RESPONSE: ${e.response?.data}");

        return ApiException(
          message: "Something went wrong",
          statusCode: e.response?.statusCode ?? 500,
        );
    }
  }

  @override
  String toString() => message;
}