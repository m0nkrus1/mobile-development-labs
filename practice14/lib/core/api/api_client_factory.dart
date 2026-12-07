import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_client.dart';

ApiClient createApiClient(
  SecureStore store, {
  String host = ApiClient.defaultHost,
}) => ApiClient(http.Client(), store, host: host);
