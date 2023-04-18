import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_translate/flutter_translate.dart';

import 'brocplan_app.dart';
import 'constants/colors.dart';

void main() async {
  var delegate = await LocalizationDelegate.create(
    supportedLocales: ['fr', 'en', 'nl'],
    fallbackLocale: 'en',
  );

  runApp(LocalizedApp(delegate, const Brocplan()));
}

class Brocplan extends StatelessWidget {
  const Brocplan({super.key});

  @override
  Widget build(BuildContext context) {
    final localizationDelegate = LocalizedApp.of(context).delegate;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    return LocalizationProvider(
      state: LocalizationProvider.of(context).state,
      child: MaterialApp(
        title: 'Brocplan',
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          localizationDelegate
        ],
        localeResolutionCallback: (deviceLocale, supportedLocales) {
          if (deviceLocale != null &&
              localizationDelegate.supportedLocales
                  .contains(Locale(deviceLocale.languageCode))) {
            print('coucou');
            print(deviceLocale);
            return deviceLocale;
          } else {
            return localizationDelegate.fallbackLocale;
          }
        },
        supportedLocales: localizationDelegate.supportedLocales,
        locale: localizationDelegate.currentLocale,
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
      ),
    );
  }
}
