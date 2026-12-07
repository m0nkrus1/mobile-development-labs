import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

class FakeUsersCache implements UsersCache {
  FakeUsersCache([this.stored]);

  List<User>? stored;
  int saves = 0;

  @override
  Future<void> save(List<User> list) async {
    stored = list;
    saves++;
  }

  @override
  Future<List<User>?> load() async => stored;
}
