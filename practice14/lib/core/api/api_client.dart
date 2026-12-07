import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, this._store, {String host = defaultHost})
    : _host = host.startsWith('http://') || host.startsWith('https://')
          ? host
          : 'https://$host';

  factory ApiClient.live(SecureStore store) => ApiClient(http.Client(), store);

  static const defaultHost = 'https://jsonplaceholder.typicode.com';

  final http.Client _client;
  final SecureStore _store;
  final String _host;

  Future<Object?> getJson(String path) => _send('GET', path);

  Future<Object?> postJson(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final request = http.Request(method, Uri.parse('$_host$path'));
    request.headers.addAll(await _headers());
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 10));
      response = await http.Response.fromStream(streamed);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    _check(response);
    return _decode(response.body);
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s >= 200 && s < 300) return;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
    throw BadResponseException('HTTP $s');
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const BadResponseException('Body is not JSON');
    }
  }
}
