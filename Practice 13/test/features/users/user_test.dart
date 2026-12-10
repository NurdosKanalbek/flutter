import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import 'test_data.dart';

void main() {
  test('real JSON parses nested values and a double latitude', () {
    final json = jsonDecode(sampleUserJson) as Map<String, dynamic>;

    final user = User.fromJson(json);

    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
  });

  test('a string id violates the JSON contract', () {
    final json = jsonDecode(sampleUserJson) as Map<String, dynamic>;
    json['id'] = '1';

    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('a numeric latitude reproduces the planted server bug', () {
    final json = {'lat': -37.3159, 'lng': '81.1496'};

    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });
}
