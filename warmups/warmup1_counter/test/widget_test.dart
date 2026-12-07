import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:warmup1_counter/main.dart';

void main() {
  testWidgets('counter updates across both screens', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CounterModel(),
        child: const MyApp(),
      ),
    );

    expect(find.text('Count: 0'), findsOneWidget);
    await tester.tap(find.text('+1'));
    await tester.pump();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.tap(find.text('Go to Second Screen'));
    await tester.pumpAndSettle();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.tap(find.text('+1'));
    await tester.pump();
    expect(find.text('Count: 2'), findsOneWidget);
  });
}
