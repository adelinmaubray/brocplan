import 'package:brocplan_flutter/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brocplan_app.dart';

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
        backgroundColor: BrocplanColor.light,
        primaryColor: BrocplanColor.primary,
        primaryColorDark: BrocplanColor.secondary,
        primaryColorLight: BrocplanColor.light,
        fontFamily: 'BalooChettan2',
      ),
      home: const BrocplanApp(),
    );
  }
}
