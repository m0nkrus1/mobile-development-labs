import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/env.dart';

// ignore_for_file: prefer_initializing_formals
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required bool dark,
    String? city,
    String? avatarPath,
    String? devApiHost,
  }) : _dark = dark,
       _city = city,
       _avatarPath = avatarPath,
       _devApiHost = devApiHost;

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devApiHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String get effectiveHost =>
      (kDebugMode && _devApiHost != null && _devApiHost!.isNotEmpty)
      ? _devApiHost!
      : Env.host;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatarPath(String path) async {
    _avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }

  Future<void> setDevApiHost(String? host) async {
    final trimmed = host?.trim();
    _devApiHost = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    notifyListeners();
    if (_devApiHost == null) {
      await _prefs.remove('dev_api_host');
    } else {
      await _prefs.setString('dev_api_host', _devApiHost!);
    }
  }
}
