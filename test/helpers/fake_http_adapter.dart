import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';

typedef FakeHandler = FutureOr<ResponseBody> Function(RequestOptions options);

/// Answers the requests of a [Dio] without network, and records them.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter([FakeHandler? handler])
    : handler = handler ?? ((_) => jsonResponse(null));

  FakeHandler handler;
  final List<RequestOptions> requests = [];

  List<RequestOptions> requestsTo(String path) =>
      requests.where((r) => r.path == path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(
  Object? data, {
  int status = 200,
  Map<String, List<String>> headers = const {},
}) {
  return ResponseBody.fromString(
    data == null ? '' : jsonEncode(data),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...headers,
    },
  );
}

Never throwOffline(RequestOptions options) {
  throw DioException.connectionError(
    requestOptions: options,
    reason: 'offline',
  );
}

/// [KeyValueStore] kept in memory.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
