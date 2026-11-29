import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:daybook/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../app/theme/app_spacing.dart';
import '../../widgets/app_modal/app_dialog.dart';
import '../../widgets/expressive_image_frame.dart';
import '../widgets/about_page_parts.dart';
import '../../widgets/form_width.dart';
import 'package:daybook/ui/app_surface/models/app_surface_enums.dart';
import 'package:daybook/ui/app_surface/widgets/app_page_background.dart';

/// 关于页面：应用信息，以及隐私说明与开源许可。
class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});

  static const String _appName = 'Daybook';
  static const String _appIconAssetPath = 'assets/app_icon/daybook_icon.png';

  static Future<String> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (info.buildNumber.trim().isEmpty) {
      return info.version;
    }
    return '${info.version}+${info.buildNumber}';
  }

  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  late final Future<String> _appVersionFuture;

  @override
  void initState() {
    super.initState();
    _appVersionFuture = AboutPage._loadAppVersion();
  }

  Future<void> _showPrivacyDialog(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;
    await showAppDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.aboutPrivacyDialogTitle),
          content: Text(l10n.aboutPrivacyDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              child: Text(l10n.commonClose),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
              child: Text(l10n.commonConfirm),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _appVersionFuture,
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        final appVersion = snapshot.data ?? '--';
        return _buildContent(context, appVersion: appVersion);
      },
    );
  }

  Widget _buildContent(BuildContext context, {required String appVersion}) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final topSafeInset = MediaQuery.paddingOf(context).top;
    final bottomSafeInset = MediaQuery.paddingOf(context).bottom;
    final contentTopPadding =
        topSafeInset + AboutHeader.contentHeight + AppSpacing.m;

    return AppPageBackground(
      area: AppBackgroundArea.settings,
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          backgroundColor: AppPageBackdrop.pageColorOf(context),
          body: Stack(
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final side = FormWidth.gutter(constraints.maxWidth);
                  return CustomScrollView(
                    slivers: <Widget>[
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          contentTopPadding,
                          side,
                          0,
                        ),
                        sliver: SliverList.list(
                          children: <Widget>[
                            AboutSectionCard(
                              child: Builder(
                                builder: (BuildContext context) {
                                  final colorScheme = Theme.of(
                                    context,
                                  ).colorScheme;
                                  return Column(
                                    children: <Widget>[
                                      Container(
                                        width: 92,
                                        height: 92,
                                        decoration: BoxDecoration(
                                          color: colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: Image.asset(
                                            AboutPage._appIconAssetPath,
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover,
                                            frameBuilder:
                                                expressiveImageFrameBuilder,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        AboutPage._appName,
                                        style: textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${l10n.aboutVersion} $appVersion',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        l10n.aboutPageSlogan,
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            // 隐私说明与开源许可。
                            AboutSectionCard(
                              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                              child: Column(
                                children: <Widget>[
                                  AboutActionTile(
                                    icon: FontAwesomeIcons.shieldHalved,
                                    title: l10n.aboutPrivacyAndData,
                                    onTap: () => _showPrivacyDialog(context),
                                  ),
                                  const Divider(height: 1),
                                  AboutActionTile(
                                    icon: FontAwesomeIcons.fileContract,
                                    title: l10n.aboutOpenSourceLicenses,
                                    onTap: () {
                                      showLicensePage(
                                        context: context,
                                        applicationName: AboutPage._appName,
                                        applicationVersion: appVersion,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.l,
                            AppSpacing.xl,
                            AppSpacing.l + bottomSafeInset,
                          ),
                          child: Builder(
                            builder: (BuildContext context) {
                              final colorScheme = Theme.of(context).colorScheme;
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    l10n.aboutFooterCopyright,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              AboutHeader(
                title: l10n.aboutTitle,
                onBack: () => Navigator.of(context).maybePop(),
                backTooltip: l10n.commonBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
