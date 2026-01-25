import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:bitrosh/config/routes.dart';
import 'package:bitrosh/config/theme.dart';
import 'package:bitrosh/kanban/board_provider.dart';
import 'package:bitrosh/l10n/generated/l10n.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BoardProvider()),
      ],
      child: const BiTroshApp(),
    ),
  );
}

class BiTroshApp extends StatelessWidget {
  const BiTroshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BiTrosh',
      theme: appTheme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', ''),
        Locale('en', ''),
      ],
      // Используем русскую локаль, так как AppLocalizations поддерживает только русскую
      // MaterialLocalizations будет использовать fallback на английскую локаль
      locale: const Locale('ru', ''),
      localeResolutionCallback: (locale, supportedLocales) {
        // Если запрашиваемая локаль не поддерживается AppLocalizations, используем русскую
        if (locale != null) {
          for (var supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }
        // Fallback на русскую локаль для AppLocalizations
        return const Locale('ru', '');
      },
      initialRoute: '/',
      routes: appRoutes,
    );
  }
}
