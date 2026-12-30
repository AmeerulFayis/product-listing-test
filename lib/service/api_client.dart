import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:productlisting/util/app_urls.dart';

import 'api_exception.dart';

enum HttpMethod { get, post, put, delete, patch }

class ApiClient {
  late final Dio dio;

  ApiClient({Dio? customDio}) {
    dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: AppUrls.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            headers: {
              "Accept": "application/json",
            },
            validateStatus: (status) {
              return status != null && status >= 200 && status < 300;
            },
          ),
        );

    // if (kDebugMode) {
    //   dio.interceptors.add(
    //     LogInterceptor(
    //       requestHeader: true,
    //       responseHeader: true,
    //       requestBody: true,
    //       responseBody: true,
    //       error: true,
    //     ),
    //   );
    // }
  }

  /// Handles normal JSON requests and Multipart File Uploads seamlessly
  Future<T> request<T>({
    required String path,
    required HttpMethod method,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    String? token,
    T Function(dynamic data)? decoder,
  }) async {
    try {
      log("URL: ${dio.options.baseUrl}$path");
      log("token: $token");

      if (data != null) {
        log("REQUEST BODY: $data");
      }

      final response = await dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method.name.toUpperCase(),
          headers: {
            if (token != null) "Authorization": "Bearer $token",
          },
        ),
      );

      // Log the exact raw response from the backend before decoding
      try {
        final prettyRawResponse = const JsonEncoder.withIndent('  ').convert(response.data);
        log("RAW RESPONSE [$path]:\n$prettyRawResponse");
      } catch (_) {
        log("RAW RESPONSE [$path]:\n${response.data}");
      }

      if (decoder != null) {
        return decoder(response.data);
      }
      return response.data as T;
    } on DioException catch (e) {
      log("DioException on path: $path | message: ${e.message}", error: e);
      throw ApiException.fromDioException(e);
    } catch (e, stackTrace) {
      log("━━━━━━━━━━━━━━━━ PARSING / CLIENT ERROR ━━━━━━━━━━━━━━━━");
      log("URL: ${dio.options.baseUrl}$path");
      log("ERROR: $e");
      log("STACKTRACE:\n$stackTrace");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      throw ApiException(message: e.toString());
    }
  }
}