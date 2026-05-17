import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:infusion_ffi_example/main.dart';

void main() {
  testWidgets('Example app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const InfusionExampleApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
