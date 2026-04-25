import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:car_service/screens/role_selection_screen.dart';

void main() {
  testWidgets('role selection screen renders both account types', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));

    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Service Provider'), findsOneWidget);
  });
}
