import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user_repository.dart';

import 'test_data.dart';

class _FakeSecureStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;
}

HttpUserRepository repositoryWith(MockClient client) {
  return HttpUserRepository(ApiClient(client, _FakeSecureStore()));
}

void main() {
  test('404 maps to NotFoundException', () async {
    final client = MockClient((_) async => http.Response('{"gone":true}', 404));

    final future = repositoryWith(client).getById(99);

    await expectLater(future, throwsA(isA<NotFoundException>()));
  });

  test('500 maps to ServerException', () async {
    final client = MockClient((_) async => http.Response('failure', 500));

    final future = repositoryWith(client).getById(1);

    await expectLater(future, throwsA(isA<ServerException>()));
  });

  test('SocketException maps to NoConnectionException', () async {
    final client = MockClient((_) async => throw const SocketException('down'));

    final future = repositoryWith(client).getById(1);

    await expectLater(future, throwsA(isA<NoConnectionException>()));
  });

  test('numeric latitude maps to a useful BadResponseException', () async {
    final json = jsonDecode(sampleUserJson) as Map<String, dynamic>;
    final address = json['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;
    geo['lat'] = -37.3159;
    final client = MockClient(
      (_) async => http.Response(jsonEncode(json), 200),
    );

    final future = repositoryWith(client).getById(1);

    await expectLater(
      future,
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.detail,
          'detail',
          'users/1: lat is not a String',
        ),
      ),
    );
  });
}
