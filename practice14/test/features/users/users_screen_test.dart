import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final repo = FakeUserRepository(fail: true);
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<UsersModel>.value(
          value: model,
          child: const UsersScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);

    repo.delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('No connection'), findsOneWidget);
  });
}
