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
        backgroundColor: const Color.fromRGBO(252, 245, 222, 1),
        primaryColor: Colors.amber,
        // primaryColorDark: const Color.fromRGBO(136, 92, 26, 1),
        primaryColorDark: Colors.brown,
        primaryColorLight: const Color.fromRGBO(252, 245, 222, 1),
        fontFamily: 'BalooChettan2',
        // colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const BrocplanApp(),
    );
  }
}
