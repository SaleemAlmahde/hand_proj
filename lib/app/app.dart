import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_proj/core/theme/app_system_ui.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/locale_provider.dart';
import '../core/theme/app_theme.dart';
import 'app_router.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'Hand',
      debugShowCheckedModeBanner: false,

      locale: locale,

      supportedLocales: AppLocalizations.supportedLocales,

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      theme: AppTheme.light,
      routerConfig: appRouter,

      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: appSystemUiStyle(),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
