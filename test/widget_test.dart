import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meetpsychology_app/theme/app_theme.dart';
import 'package:meetpsychology_app/widgets/crisis_button.dart';

void main() {
  testWidgets('CrisisSupportButton renders and opens emergency sheet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          appBar: null,
          body: Center(child: CrisisSupportButton()),
        ),
      ),
    );

    expect(find.byIcon(Icons.health_and_safety_rounded), findsOneWidget);
    await tester.tap(find.byType(CrisisSupportButton));
    await tester.pumpAndSettle();

    expect(find.text('Acil Psikolojik Destek Hatları'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('183'), findsOneWidget);
  });
}
