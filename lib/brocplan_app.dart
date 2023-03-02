import 'package:brocplan_flutter/colors/colors.dart';
import 'package:brocplan_flutter/utils/divider_utils.dart';
import 'package:brocplan_flutter/utils/list_tite_utils.dart';
import 'package:brocplan_flutter/widgets/contact.dart';
import 'package:brocplan_flutter/widgets/map.dart';
import 'package:brocplan_flutter/widgets/webview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BrocplanApp extends StatefulWidget {
  const BrocplanApp({Key? key}) : super(key: key);

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp> {
  int selectedPageIndex = 0;
  String appBarTitle = 'Map';
  bool displayAppBar = true;
  static MapType mapType = MapType.normal;
  static Set<Marker> markers = {};

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = <Widget>[
      MapWidget(mapType: mapType, markers: markers),
      const WebviewWidget(),
      const ContactWidget(),
    ];

    print('build app');
    print('mapstyle: $mapType');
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
              iconTheme: const IconThemeData(color: Colors.white),
              backgroundColor: BrocplanColor.primary,
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.black,
                statusBarIconBrightness: Brightness.light, // Android
                statusBarBrightness: Brightness.light, // iOS
              ),
            )
          : null,
      body: IndexedStack(
        index: selectedPageIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        selectedItemColor: Theme.of(context).primaryColorDark,
        unselectedItemColor: Theme.of(context).primaryColorLight,
        showUnselectedLabels: false,
        currentIndex: selectedPageIndex,
        onTap: _onBottomNavigationBarTap,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.map_rounded),
            label: 'Map',
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.web_rounded),
            label: 'Booking',
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            label: 'Contact',
            backgroundColor: BrocplanColor.primary,
          ),
        ],
      ),
      drawer: selectedPageIndex != 0
          ? null
          : Drawer(
              backgroundColor: BrocplanColor.light,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(
                    height: 300.0,
                    child: DrawerHeader(
                      decoration: BoxDecoration(
                          color: BrocplanColor.light,
                          image: DecorationImage(
                            scale: 1.85,
                            image: AssetImage(
                                'assets/images/logo_yellow_transparent.png'),
                            fit: BoxFit.scaleDown,
                          )),
                      child: null,
                    ),
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Roadmap',
                    icon: Icons.map_rounded,
                    isSelected: mapType == MapType.normal,
                    onTapFunction: _setRoadMap,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Satellite',
                    icon: Icons.satellite_rounded,
                    isSelected: mapType == MapType.satellite,
                    onTapFunction: _setSatellite,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'List',
                    icon: Icons.list_rounded,
                    onTapFunction: _displayList,
                  ),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                    text: 'Add a marker',
                    icon: Icons.add_location_alt_rounded,
                    onTapFunction: _addMarker,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Remove all makers',
                    icon: Icons.location_off_rounded,
                    onTapFunction: _removeMarker,
                  ),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                      text: 'Tent',
                      icon: Icons.local_drink_rounded,
                      onTapFunction: _tentLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Food Trucks',
                      icon: Icons.restaurant_rounded,
                      onTapFunction: _foodTruckLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Parking',
                      icon: Icons.local_parking_rounded,
                      onTapFunction: _parkingsLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Toilets',
                      icon: Icons.family_restroom_rounded,
                      onTapFunction: _toiletsLayers,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Rescue Squad',
                      icon: Icons.local_hospital_rounded,
                      onTapFunction: _rescueSquadLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Info',
                      icon: Icons.info_rounded,
                      onTapFunction: _infoLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Entries',
                      icon: Icons.exit_to_app_rounded,
                      onTapFunction: _entriesLayer,
                      isSelected: true),
                  ListTileUtils.getDrawerListTile(
                      text: 'Activities',
                      icon: Icons.smart_toy_rounded,
                      onTapFunction: _activitiesSquadLayer,
                      isSelected: true),
                  DividerUtils.getDrawerDivider(),
                  ListTileUtils.getDrawerListTile(
                    text: 'Display all layers',
                    icon: Icons.layers_rounded,
                    onTapFunction: _allLayers,
                  ),
                  ListTileUtils.getDrawerListTile(
                    text: 'Hide all layers',
                    icon: Icons.layers_clear_rounded,
                    onTapFunction: _clearAllLayers,
                  ),
                  DividerUtils.getDrawerDivider(),
                ],
              ),
            ),
    );
  }

  void _onBottomNavigationBarTap(int index) {
    setState(() {
      selectedPageIndex = index;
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

  _setRoadMap() {
    setState(() {
      mapType = MapType.normal;
    });
  }

  _setSatellite() {
    setState(() {
      mapType = MapType.satellite;
    });
  }

  _displayList() {
    setState(() {
      print('display list');
    });
  }

  _addMarker() {
    setState(() {
      print('add marker');
    });
  }

  _removeMarker() {
    setState(() {
      print('remove marker');
    });
  }

  _tentLayer() {
    setState(() {
      print('tent');
    });
  }

  _foodTruckLayer() {
    setState(() {
      print('food trucs');
    });
  }

  _parkingsLayer() {
    setState(() {
      print('Parkings');
    });
  }

  _toiletsLayers() {
    setState(() {
      print('toilets');
    });
  }

  _rescueSquadLayer() {
    setState(() {
      print('rescue');
    });
  }

  _infoLayer() {
    setState(() {
      print('info');
    });
  }

  _entriesLayer() {
    setState(() {
      print('entries');
    });
  }

  _activitiesSquadLayer() {
    setState(() {
      print('activities');
    });
  }

  _allLayers() {
    setState(() {
      print('all layers');
    });
  }

  _clearAllLayers() {
    setState(() {
      print('clear all layers');
    });
  }
}
