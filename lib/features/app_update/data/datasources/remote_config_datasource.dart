import 'package:dio/dio.dart';

/// Reads the remote JSON configuration (`APP_CONFIG_URL`, #145).
///
/// A plain static file is enough (object storage, CDN, the API's public
/// directory): no endpoint is needed on the backend. Format documented in
/// `docs/release.md`.
abstract class RemoteConfigDatasource {
  Future<Map<String, dynamic>> fetch();
}

class HttpRemoteConfigDatasource implements RemoteConfigDatasource {
  HttpRemoteConfigDatasource({required this.url, Dio? dio})
    : _dio =
          dio ??
          Dio(BaseOptions(connectTimeout: _timeout, receiveTimeout: _timeout));

  static const _timeout = Duration(seconds: 5);

  final String url;
  final Dio _dio;

  @override
  Future<Map<String, dynamic>> fetch() async {
    final response = await _dio.get<Map<String, dynamic>>(
      url,
      options: Options(
        responseType: ResponseType.json,
        headers: {'Cache-Control': 'no-cache'},
      ),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty remote configuration');
    }
    return data;
  }
}
