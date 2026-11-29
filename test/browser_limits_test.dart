import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daybook/core/database/app_database.dart';
import 'package:daybook/core/services/app_features.dart';
import 'package:daybook/core/services/app_platform.dart';
import 'package:daybook/core/services/app_service.dart';
import 'package:daybook/core/services/settings_service.dart';
import 'package:daybook/ui/widgets/color_palette_families.dart';
import 'package:daybook/l10n/app_localizations.dart';
import 'package:daybook/ui/diaries/models/diary_toolbar_preferences.dart';
import 'package:daybook/ui/settings/pages/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('nothing that needs device files is offered', () {
    expect(AppPlatform.supportsFiles, isFalse);
    expect(AppFeatures.defaults.mindMaps, isFalse);
  });

  test('the default theme color is one of the picker colors', () {
    final colors = [
      for (final family in kColorPaletteFamilies)
        for (final color in family.colors) color.toARGB32(),
    ];
    expect(colors, contains(SettingsService.defaultThemeSeedColorValue));
    expect(colors, isNot(contains(0xFF1E6586)));
  });

  test('the editor toolbar has no media, recording or AI tools', () {
    expect(
      diaryToolbarUnavailableItems(),
      containsAll(<DiaryToolbarItem>[
        DiaryToolbarItem.image,
        DiaryToolbarItem.video,
        DiaryToolbarItem.attachment,
        DiaryToolbarItem.recording,
        DiaryToolbarItem.ai,
      ]),
    );
  });

  testWidgets('settings list no device-only pages', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsRoutePage(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.settingsAppearance), findsOneWidget);
    expect(find.text(l10n.settingsTagManagement), findsOneWidget);
    expect(find.text(l10n.settingsAbout), findsOneWidget);
    expect(find.text(l10n.settingsGroupDataSecurity), findsNothing);
    expect(find.text(l10n.settingsDataManagement), findsNothing);
    expect(find.text(l10n.aiSettingsTitle), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
