import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ✅ تصحيح: اسم الـ package الصحيح هو school_app
import 'package:school_app/app.dart';

void main() {
  testWidgets('SchoolApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SchoolApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
