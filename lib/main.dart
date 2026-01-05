import 'package:brocplan/brocplan_app.dart';
import 'package:brocplan/utils/http_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants/colors.dart';
import 'l10n/intl.dart';

void main() {
  runApp(const Brocplan());
}

class Brocplan extends StatelessWidget {
  const Brocplan({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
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
      home: FutureBuilder<CategoriesResult>(
        future: HttpUtils.getCategories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: BrocplanColor.light,
              child: const Center(
                child: CircularProgressIndicator(color: BrocplanColor.primary),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final data = snapshot.data!;
            return BrocplanApp(
              noInternetConnection: data.noInternetConnection,
              allCategories: data.categories,
            );
          }
        },
      ),
    );
  }
}
