import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tanseeq/tanseeq_app.dart';

void main() {
  testWidgets('Tanseeq App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TanseeqApp());

    // Wait for the async HTTP fetch to time out and fall back to local mock data
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Verify that the title is present
    expect(find.textContaining('تنسيقي'), findsAtLeast(1));

    // Verify that the branch picker science_nature exists
    expect(find.textContaining('علمي علوم'), findsOneWidget);
  });
}
