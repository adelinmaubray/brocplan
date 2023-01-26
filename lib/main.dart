import 'package:brocplan_flutter/colors/colors.dart';
import 'package:flutter/material.dart';

import 'brocplan_app.dart';

void main() {
  runApp(const Brocplan());
}

class Brocplan extends StatelessWidget {
  const Brocplan({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brocplan',
      theme: ThemeData(
        useMaterial3: true,
        backgroundColor: BrocplanColor.light,
        primaryColor: BrocplanColor.primary,
        // primaryColorDark: const Color.fromRGBO(136, 92, 26, 1),
        primaryColorDark: BrocplanColor.secondary,
        primaryColorLight: BrocplanColor.light,
        fontFamily: 'BalooChettan2',
        // colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const BrocplanApp(),
    );
  }
}
