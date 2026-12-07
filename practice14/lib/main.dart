import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/flutter_secure_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/file_users_cache.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatarPath = await prefs.getString('avatarPath');
  final devHost = kDebugMode ? await prefs.getString('dev_api_host') : null;
  final host = (devHost != null && devHost.isNotEmpty) ? devHost : Env.host;

  final SecureStore store = const FlutterSecureStore();
  final token = await store.readToken();

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(
          ApiClient(http.Client(), const FlutterSecureStore(), host: host),
          FileUsersCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        Provider<SecureStore>.value(value: store),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatarPath: avatarPath,
            devApiHost: devHost,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(store, signedIn: token != null),
        ),
        ChangeNotifierProvider(create: (_) => UsersModel(repo)..load()),
      ],
      child: const App(),
    ),
  );
}
