import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info/app_info.dart';
import 'api_constants.dart';
import 'api_exception.dart';
import 'app_version_interceptor.dart';
import 'jwt_interceptor.dart';
import 'token_storage.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return DioClient(
    tokenStorage: tokenStorage,
    appInfo: ref.watch(appInfoProvider),
    onUpgradeRequired: () =>
        ref.read(serverRequiresUpdateProvider.notifier).state = true,
  );
});

class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    AppInfo appInfo = AppInfo.unknown,
    void Function()? onUpgradeRequired,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(JwtInterceptor(tokenStorage: tokenStorage));
    _dio.interceptors.add(
      AppVersionInterceptor(
        appInfo: appInfo,
        onUpgradeRequired: onUpgradeRequired,
      ),
    );
    // Request logs contain passwords and JWTs: debug builds only.
    if (kDebugMode) _addLogInterceptor();
  }

  void _addLogInterceptor() {
    _dio.interceptors.add(
      LogInterceptor(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        // ignore: avoid_print
        logPrint: print,
      ),
    );
  }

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

  Future<Response<T>> post<T>(String path, {dynamic data}) async {
    try {
      return await _dio.post<T>(path, data: data);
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
