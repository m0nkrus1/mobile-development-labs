import 'user.dart';

abstract interface class UsersCache {
  Future<void> save(List<User> list);
  Future<List<User>?> load();
}
