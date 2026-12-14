import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_reader_client/core/database/database.dart';
import 'package:web_reader_client/core/network/base_url_provider.dart';
import 'package:web_reader_client/main.dart';

void main() {
  testWidgets(
      'WebReaderApp auto-triggers Server Config on empty URL, saves config, and switches tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final inMemoryDb = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(inMemoryDb),
        ],
        child: const WebReaderApp(),
      ),
    );

    // Initial frame triggers addPostFrameCallback which opens ServerConfigDialog
    await tester.pumpAndSettle();

    // Verify Server Configuration dialog automatically opened because URL is empty
    expect(find.text('Server Configuration'), findsOneWidget);
    expect(find.text('Save & Apply'), findsOneWidget);

    // Enter a new tunnel URL and save
    final textField = find.byType(TextField);
    await tester.enterText(
        textField, 'https://custom-tunnel.trycloudflare.com');
    await tester.tap(find.text('Save & Apply'));
    await tester.pumpAndSettle();

    // Dialog closed, base URL updated
    expect(find.text('Server Configuration'), findsNothing);

    // Verify Bookshelf renders with header and empty state
    expect(find.text('Bookshelf'), findsAtLeastNWidgets(1));
    expect(find.text('Your Bookshelf is Empty'), findsOneWidget);
    expect(find.text('Discover Novels'), findsOneWidget);

    // Tap cloud sync icon in AppBar to manually reopen Server Config Dialog
    final cloudButton = find.byIcon(Icons.cloud_sync);
    expect(cloudButton, findsOneWidget);
    await tester.tap(cloudButton);
    await tester.pumpAndSettle();

    // Verify dialog reopened
    expect(find.text('Server Configuration'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Server Configuration'), findsNothing);

    // Tap "Discover Novels" CTA to switch to Search Tab
    await tester.tap(find.text('Discover Novels'));
    await tester.pumpAndSettle();

    // Verify Search screen is now active
    expect(find.text('Global Search'), findsOneWidget);
    expect(find.text('All Sources'), findsOneWidget);

    await inMemoryDb.close();
  });
}
