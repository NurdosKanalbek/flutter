import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static const users = [
    User(
      id: 1,
      name: 'Aida Nurlanova',
      username: 'aida',
      email: 'aida@example.com',
      phone: '+7 700 111 22 33',
      website: 'example.com',
      address: Address(
        street: 'Abay Avenue',
        suite: '12',
        city: 'Almaty',
        zipcode: '050000',
        geo: Geo(lat: 43.2389, lng: 76.8897),
      ),
      company: (name: 'KBTU', catchPhrase: 'Learn by building'),
    ),
    User(
      id: 2,
      name: 'Dias Seitkali',
      username: 'dias',
      email: 'dias@example.com',
      phone: '+7 701 444 55 66',
      address: Address(
        street: 'Dostyk Street',
        suite: '8',
        city: 'Astana',
        zipcode: '010000',
        geo: Geo(lat: 51.1694, lng: 71.4491),
      ),
      company: (name: 'Demo', catchPhrase: 'Offline first'),
    ),
  ];

  Future<void> _wait() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: users, fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return users.firstWhere((user) => user.id == id);
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return draft;
  }
}
