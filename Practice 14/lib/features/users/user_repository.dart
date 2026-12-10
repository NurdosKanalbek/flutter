import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, [this._cache = const UsersCache()]);

  final ApiClient _api;
  final UsersCache _cache;

  Future<List<User>> _fetch() async {
    final uri = Uri.https(_api.host, '/users');
    final http.Response response = await _api.get(uri);
    final dynamic data = _api.decode(response);
    try {
      if (data is! List) {
        throw const BadResponseException('users: expected JSON list');
      }
      return data
          .map((item) => _parseUser(item, 'users'))
          .toList(growable: false);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw BadResponseException('users: $e');
    }
  }

  User _parseUser(Object? value, String context) {
    try {
      final json = value as Map<String, dynamic>;
      final address = json['address'] as Map<String, dynamic>;
      final geo = address['geo'] as Map<String, dynamic>;
      if (geo['lat'] is! String) {
        throw BadResponseException('$context: lat is not a String');
      }
      return User.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('$context: $error');
    }
  }

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final uri = Uri.https(_api.host, '/users/$id');
    final http.Response response = await _api.get(uri);
    return _parseUser(_api.decode(response), 'users/$id');
  }

  @override
  Future<User> create(User draft) async {
    final uri = Uri.https(_api.host, '/users');
    final http.Response response = await _api.post(
      uri,
      body: jsonEncode(draft.toJson()),
      additionalHeaders: const {'Content-Type': 'application/json'},
    );
    if (response.statusCode != 201) {
      throw ServerException(response.statusCode);
    }
    return _parseUser(_api.decode(response), 'create user');
  }
}
