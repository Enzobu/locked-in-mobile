import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_constants.dart';
import 'api_exception.dart';
import 'jwt_interceptor.dart';
import 'redacting_log_interceptor.dart';
import 'session_events.dart';
import 'token_refresher.dart';
import 'token_storage.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final sessionEvents = ref.watch(sessionEventsProvider);
  return DioClient(
    tokenStorage: tokenStorage,
    onSessionExpired: sessionEvents.notifySessionExpired,
  );
});

class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    void Function()? onSessionExpired,
    bool logRequests = kDebugMode,
    @visibleForTesting HttpClientAdapter? httpClientAdapter,
  }) {
    _dio = Dio(_baseOptions());
    final refreshDio = Dio(_baseOptions());
    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
      refreshDio.httpClientAdapter = httpClientAdapter;
    }
    _dio.interceptors.add(
      JwtInterceptor(
        tokenStorage: tokenStorage,
        retryDio: _dio,
        refresher: TokenRefresher(dio: refreshDio),
        onSessionExpired: onSessionExpired,
      ),
    );
    // Never in release: the device logs are readable by other tools.
    if (logRequests) {
      _dio.interceptors.add(RedactingLogInterceptor());
      refreshDio.interceptors.add(RedactingLogInterceptor());
    }
  }

  static BaseOptions _baseOptions() => BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: ApiConstants.connectTimeout,
    receiveTimeout: ApiConstants.receiveTimeout,
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  );

  late final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> put<T>(String path, {dynamic data}) async {
    try {
      return await _dio.put<T>(path, data: data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> patch<T>(String path, {dynamic data}) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        options: Options(
          headers: {'Content-Type': 'application/merge-patch+json'},
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    try {
      return await _dio.delete<T>(path);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
