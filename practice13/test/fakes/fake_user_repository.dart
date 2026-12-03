import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

const fakeUsers = [
  User(
    id: 1,
    name: 'Leanne Graham',
    username: 'Bret',
    email: 'Sincere@april.biz',
    address: Address(
      street: 'Kulas Light',
      suite: 'Apt. 556',
      city: 'Gwenborough',
      zipcode: '92998-3874',
      geo: Geo(lat: -37.3159, lng: 81.1496),
    ),
    phone: '1-770-736-8031 x56442',
    website: 'hildegard.org',
  ),
  User(
    id: 2,
    name: 'Ervin Howell',
    username: 'Antonette',
    email: 'Shanna@melissa.tv',
    address: Address(
      street: 'Victor Plains',
      suite: 'Suite 879',
      city: 'Wisokyburgh',
      zipcode: '90566-7771',
      geo: Geo(lat: -43.9509, lng: -34.4618),
    ),
    phone: '010-692-6593 x09125',
    website: 'anastasia.net',
  ),
];

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  Duration delay;

  Future<void> _gate() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _gate();
    return (items: List<User>.of(fakeUsers), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _gate();
    return fakeUsers.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _gate();
    return User(
      id: fakeUsers.length + 1,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      address: draft.address,
      phone: draft.phone,
      website: draft.website,
    );
  }
}
