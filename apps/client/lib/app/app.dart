import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'brand.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget: theme, localization and routing.
///
/// The UI is English only for now (user decision, ADR-0014); strings still live in ARB files so
/// another language is one file away.
class SetuApp extends ConsumerWidget {
  /// Creates the app. [locale] forces a language (tests, later a Settings override);
  /// null follows the system language.
  const SetuApp({super.key, this.locale});

  /// Forced locale, or null to follow the system.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Brand.name,
      theme: buildSetuTheme(Brightness.light),
      darkTheme: buildSetuTheme(Brightness.dark),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
