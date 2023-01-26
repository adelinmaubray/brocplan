import 'package:brocplan_flutter/colors/colors.dart';
import 'package:brocplan_flutter/widgets/contact.dart';
import 'package:brocplan_flutter/widgets/map.dart';
import 'package:brocplan_flutter/widgets/webview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BrocplanApp extends StatefulWidget {
  const BrocplanApp({Key? key}) : super(key: key);

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp> {
  int selectedIndex = 0;
  String appBarTitle = 'Map';
  bool displayAppBar = true;

  static const List<Widget> pages = <Widget>[
    MapWidget(),
    WebviewWidget(),
    ContactWidget(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
      switch (index) {
        case 0:
          appBarTitle = 'Map';
          displayAppBar = true;
          break;
        case 1:
          displayAppBar = false;
          break;
        case 2:
          appBarTitle = 'Contact';
          displayAppBar = true;
          break;
        default:
          throw UnimplementedError('No Widget for $index');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: displayAppBar
          ? AppBar(
        title: Text(
                appBarTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              backgroundColor: BrocplanColor.primary,
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.black,
                statusBarIconBrightness: Brightness.light, // Android
                statusBarBrightness: Brightness.light, // iOS
              ),
            )
          : null,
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
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.web),
            label: 'Website',
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.phone_in_talk),
            label: 'Contact',
            backgroundColor: BrocplanColor.primary,
          ),
        ],
      ),
    );
  }
}
