import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:warmup2_list/main.dart';

void main() {
  testWidgets('shows error with Retry, then data on recovery', (tester) async {
    final repo = FakeItemsRepository(items: const ['Item 1'], shouldFail: true);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ItemsModel(repo)..load(),
        child: const MyApp(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
  });
}
