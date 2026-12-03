import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'user_json.dart';

http.Client plantedLatClient() => MockClient(
      (_) async => http.Response('[$plantedLatJson]', 200),
    );
