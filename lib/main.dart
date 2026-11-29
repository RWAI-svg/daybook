import 'package:flutter/material.dart';
import 'package:daybook/app/app_root_shell.dart';
import 'package:daybook/app/launch_brand_mark.dart';
import 'package:daybook/app/launch_splash_theme.dart';
import 'package:daybook/core/services/third_party_licenses.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerThirdPartyLicenses();
  runApp(
    AppRootShell(
      launchBrandMark: args.contains(launchBrandMarkEntrypointArg),
      launchSeedColor: LaunchSplashTheme.seedFromEntrypointArgs(args),
    ),
  );
}
