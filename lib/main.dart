import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brocplan_app.dart';
import 'constants/colors.dart';

void main() {
  runApp(const Brocplan());
}

class Brocplan extends StatelessWidget {
  const Brocplan({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    return MaterialApp(
      title: 'Brocplan',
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
