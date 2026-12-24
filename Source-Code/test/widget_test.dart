import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tevora/app.dart';
import 'package:tevora/data/storage_service.dart';
import 'package:tevora/data/tevora_store.dart';

void main() {
  testWidgets('Tevora renders home shell and switches across all 4 tabs',
      (tester) async {
    final store = TevoraStore(InMemoryStorageService());
    await store.init();

    await tester.pumpWidget(TevoraApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Tevora'), findsOneWidget);
    expect(find.text('Your Neighbourhood Sports Hub'), findsOneWidget);

    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('Green Park Strikers'), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Launch a Neighbourhood Team'), findsOneWidget);

    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();
    expect(find.text('Needs & Resources'), findsOneWidget);
    expect(find.text('Replace frayed net on Court 2'), findsOneWidget);
  });

  testWidgets('Toggling theme mode updates MaterialApp theme', (tester) async {
    final store = TevoraStore(InMemoryStorageService());
    await store.init();

    await tester.pumpWidget(TevoraApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(store.themeMode, ThemeMode.dark);
  });
}
