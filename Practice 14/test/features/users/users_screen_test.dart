import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

class _RetryRepository extends FakeUserRepository {
  _RetryRepository() : super(fail: true);

  final retry = Completer<UsersResult>();
  int calls = 0;

  @override
  Future<UsersResult> getAll() {
    calls++;
    return calls == 1 ? super.getAll() : retry.future;
  }
}

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final repository = _RetryRepository();
    final model = UsersModel(repository);
    await model.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.retry.complete((items: const <User>[], fromCache: false));
    await tester.pump();
  });
}
