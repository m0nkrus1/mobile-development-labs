import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;
  List<User> _items = const [];
  bool _loading = false;
  bool _fromCache = false;
  ApiException? _error;

  List<User> get items => _items;
  bool get loading => _loading;
  bool get fromCache => _fromCache;
  ApiException? get error => _error;

  List<String> get cities => ({
        for (final u in _items)
          if (u.address.city.isNotEmpty) u.address.city,
      }.toList()
        ..sort());

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await _repo.getAll();
      _items = r.items;
      _fromCache = r.fromCache;
    } on ApiException catch (e) {
      _items = const [];
      _fromCache = false;
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }
}
