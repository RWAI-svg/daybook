import 'dart:async';

import 'package:daybook/core/database/app_database.dart';
import 'package:daybook/core/services/app_service.dart';
import 'package:daybook/l10n/app_localizations.dart';
import 'package:daybook/ui/todos/widgets/todo_quick_add_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('place and weather hints promise no auto-fetch button', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final hint in [
        l10n.contextLocationInputHint,
        l10n.contextWeatherInputHint,
      ]) {
        expect(
          hint,
          isNot(matches(RegExp('auto|自动|自動|автомат', caseSensitive: false))),
          reason: '$locale: $hint',
        );
      }
    }
  });

  // No reminders where the platform cannot deliver them, which the browser
  // cannot; Fuchsia stands in for it here.
  testWidgets('a new to-do offers no reminders', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showTodoQuickAddSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.todoFieldRepeat), findsOneWidget);
    expect(find.text(l10n.todoFieldReminders), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    // Closing waits for the streams the sheet opened, which only advance while
    // the test clock does, so it cannot be awaited here.
    unawaited(db.close());
    await tester.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
