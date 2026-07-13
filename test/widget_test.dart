import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_manager_exam_standard/main.dart';

void main() {
  testWidgets('Smoke test user manager app', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: UserManagerApp()));

    // Verify that the title is 'User Manager'.
    expect(find.text('User Manager'), findsOneWidget);
  });
}
