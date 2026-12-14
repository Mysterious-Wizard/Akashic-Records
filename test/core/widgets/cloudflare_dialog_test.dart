import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/widgets/cloudflare_dialog.dart';

void main() {
  testWidgets('ServerConfigDialog rejects insecure server URLs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ServerConfigDialog(barrierDismissible: true),
          ),
        ),
      ),
    );

    expect(find.text('Server Configuration'), findsOneWidget);
    expect(find.text('Test'), findsOneWidget);
    expect(find.text('Save & Apply'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'http://reader.example');
    await tester.tap(find.text('Test'));
    await tester.pump();
    expect(find.text('Enter an HTTPS server address without a path'),
        findsOneWidget);
  });
}
