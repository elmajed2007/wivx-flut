import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wivx_flut/src/app.dart';

void main() {
  testWidgets('app builds and shows a router-based MaterialApp',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: WivxApp()));
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
