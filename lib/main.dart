import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brocplan_app.dart';
import 'constants/colors.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const Brocplan());
}

class Brocplan extends StatelessWidget {
  const Brocplan({super.key});

  // https://event.is-very-good.org/acceptance/api/brocplan

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brocplan',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: BrocplanColor.primary,
        primaryColorDark: BrocplanColor.secondary,
        primaryColorLight: BrocplanColor.light,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: BrocplanColor.secondary,
          selectionColor: BrocplanColor.selectedColor,
          selectionHandleColor: BrocplanColor.secondary,
        ),
        appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
        dividerTheme: const DividerThemeData(color: Colors.transparent),
        fontFamily: 'BalooChettan2',
      ),
      home: const BrocplanApp(),
    );
  }
}
