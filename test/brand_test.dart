import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the package is named daybook', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      matches(RegExp(r'^name: daybook\s*$', multiLine: true)),
    );
  });

  test('no interface text uses the old name', () {
    final old = RegExp('jotsy|拾羽', caseSensitive: false);
    final found = <String>[];
    for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
      if (!file.path.endsWith('.arb')) continue;
      final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      for (final entry in arb.entries) {
        final value = entry.value;
        if (value is String && old.hasMatch(value)) {
          found.add('${file.path}: ${entry.key}');
        }
      }
    }
    expect(found, isEmpty);
  });

  test('the web app is named Daybook', () {
    final manifest =
        jsonDecode(File('web/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    expect(manifest['name'], 'Daybook');
    expect(manifest['theme_color'], '#8E4585');
    expect(
      File('web/index.html').readAsStringSync(),
      contains('<title>Daybook</title>'),
    );
  });

  // NOTICE credits the original on purpose; this file has to name what it bans.
  test('no file points back to the original author', () {
    final old = RegExp(
      'cikeseven|柒月|sisct|jotsy|拾羽|678136434|node_diary',
      caseSensitive: false,
    );
    final tracked =
        Process.runSync('git', ['ls-files', '-z'], stdoutEncoding: utf8).stdout
            as String;
    final found = <String>[];
    for (final path in tracked.split('\u0000')) {
      if (path.isEmpty || path == 'NOTICE' || path == 'test/brand_test.dart') {
        continue;
      }
      final file = File(path);
      if (!file.existsSync()) continue;
      final String text;
      try {
        text = utf8.decode(file.readAsBytesSync());
      } on FormatException {
        continue; // binary
      }
      if (old.hasMatch(text) || old.hasMatch(path)) found.add(path);
    }
    expect(found, isEmpty);
  });

  test('every bundled asset path exists', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final match in RegExp(
      r'^\s+- (?:asset: )?((?:assets|docs)/\S+)\s*$',
      multiLine: true,
    ).allMatches(pubspec)) {
      final path = match[1]!;
      expect(
        path.endsWith('/')
            ? Directory(path).existsSync()
            : File(path).existsSync(),
        isTrue,
        reason: path,
      );
    }
    expect(pubspec, isNot(contains('docs/releases')));
    expect(File('NOTICE').existsSync(), isTrue);
    expect(File('LICENSE').existsSync(), isTrue);
  });

  // Without these the web engine downloads fonts from Google. The local answer
  // has to be a real font: the engine retries a failed download forever.
  test('the browser gets its fallback fonts from the app itself', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      matches(RegExp(r'family: Roboto\s*$', multiLine: true)),
    );
    expect(File('assets/fonts/roboto/Roboto-Regular.ttf').existsSync(), isTrue);
    expect(
      File('web/flutter_bootstrap.js').readAsStringSync(),
      contains(
        "fontFallbackBaseUrl: "
        "'assets/assets/fonts/roboto/Roboto-Regular.ttf?missing='",
      ),
    );
  });

  // Its web plugin loads a script from accounts.google.com on every start.
  test('Google sign-in is not part of the app', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('google_sign_in:')),
    );
  });

  test('the app icon is the Daybook icon', () {
    expect(File('assets/app_icon/daybook_icon.png').existsSync(), isTrue);
    expect(File('assets/app_icon/mingcute_icon.png').existsSync(), isFalse);
  });
}
