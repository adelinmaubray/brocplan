import 'package:brocplan_flutter/views/contact.dart';
import 'package:brocplan_flutter/views/map.dart';
import 'package:brocplan_flutter/views/webview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BrocplanApp extends StatefulWidget {
  const BrocplanApp({Key? key}) : super(key: key);

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp> {
  int selectedIndex = 0;

  static const List<Widget> pages = <Widget>[
    MapWidget(),
    WebviewWidget(),
    ContactWidget(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Brocplan',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Colors.amber,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.black,
          statusBarIconBrightness: Brightness.light, // Android
          statusBarBrightness: Brightness.light, // iOS
        ),
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        selectedItemColor: Theme.of(context).primaryColorDark,
        unselectedItemColor: Theme.of(context).primaryColorLight,
        showUnselectedLabels: false,
        currentIndex: selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
            backgroundColor: Colors.amber,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.web),
            label: 'Website',
            backgroundColor: Colors.amber,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.phone_in_talk),
            label: 'Contact',
            backgroundColor: Colors.amber,
          ),
        ],
      ),
    );
  }
}
