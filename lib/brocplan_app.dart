import 'package:brocplan/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants/colors.dart';
import 'l10n/intl.dart';
import 'models/layer.dart';
import 'models/map_type.dart';
import 'utils/ui/divider_utils.dart';
import 'utils/ui/list_tile_utils.dart';
import 'widgets/contact.dart';
import 'widgets/map_temp.dart';
import 'widgets/webview.dart';

class BrocplanApp extends StatefulWidget {
  final List<Category> categories;

  const BrocplanApp({super.key, required this.categories});

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp> {
  // Widgets
  int selectedPageIndex = 0;
  String? appBarTitle;
  bool displayAppBar = true;

  // Element for drawer menu
  MapType mapType = MapType.normal;
  Map<String, Layer> layers = {};

  // GlobalKey of MapWidget
  final GlobalKey<MapState> mapKey = GlobalKey();

  // final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  // @override
  // void initState() {
  //   super.initState();
  //   // open the drawer at app startup
  //   Timer.run(() => scaffoldKey.currentState?.openDrawer());
  // }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = <Widget>[
      MapWidget(
        key: mapKey,
        categories: widget.categories,
        updateAppState: updateState,
      ),
      const WebviewWidget(),
      ContactWidget(),
    ];

    return Scaffold(
      // key: scaffoldKey,
      appBar: displayAppBar
          ? AppBar(
              title: Text(
                appBarTitle ?? AppLocalizations.of(context)!.map,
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
      body: IndexedStack(index: selectedPageIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        selectedItemColor: Theme.of(context).primaryColorDark,
        unselectedItemColor: Theme.of(context).primaryColorLight,
        showUnselectedLabels: false,
        currentIndex: selectedPageIndex,
        onTap: onBottomNavigationBarTap,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.map_rounded),
            label: AppLocalizations.of(context)!.map,
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.web_rounded),
            label: AppLocalizations.of(context)!.booking,
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info_outline_rounded),
            label: AppLocalizations.of(context)!.contact,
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
                        color: Colors.transparent,
                        image: DecorationImage(
                          scale: 1.85,
                          image: AssetImage(
                            'assets/images/logo_yellow_transparent.png',
                          ),
                          fit: BoxFit.scaleDown,
                        ),
                      ),
                      child: null,
                    ),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_roadmap,
                    icon: Icons.map_rounded,
                    isSelected: mapType == MapType.normal,
                    onTapFunction: () => mapKey.currentState?.setMapType(
                      context,
                      MapType.normal,
                    ),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_satellite,
                    icon: Icons.satellite_rounded,
                    isSelected: mapType == MapType.satellite,
                    onTapFunction: () => mapKey.currentState?.setMapType(
                      context,
                      MapType.satellite,
                    ),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_eat,
                    icon: Icons.list_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.displayList(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_add_marker,
                    icon: Icons.add_location_alt_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.addMarker(context),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_remove_markers,
                    icon: Icons.location_off_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.removeMarkers(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_entries,
                    icon: Icons.exit_to_app_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_entrees'),
                    isSelected: layers['layer_entrees'] != null
                        ? layers['layer_entrees']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_parkings,
                    icon: Icons.local_parking_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_parking'),
                    isSelected: layers['layer_parking'] != null
                        ? layers['layer_parking']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_tents,
                    icon: Icons.local_drink_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_chapiteaux'),
                    isSelected: layers['layer_chapiteaux'] != null
                        ? layers['layer_chapiteaux']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_food_trucks,
                    icon: Icons.restaurant_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_foodtruck'),
                    isSelected: layers['layer_foodtruck'] != null
                        ? layers['layer_foodtruck']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_toilets,
                    icon: Icons.family_restroom_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_toilettes'),
                    isSelected: layers['layer_toilettes'] != null
                        ? layers['layer_toilettes']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_info,
                    icon: Icons.info_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_info'),
                    isSelected: layers['layer_info'] != null
                        ? layers['layer_info']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_activities,
                    icon: Icons.smart_toy_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_activitees'),
                    isSelected: layers['layer_activitees'] != null
                        ? layers['layer_activitees']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_rescue,
                    icon: Icons.local_hospital_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_secours'),
                    isSelected: layers['layer_secours'] != null
                        ? layers['layer_secours']!.display
                        : false,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_exits,
                    icon: Icons.directions_car_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.layerTap('layer_sorties'),
                    isSelected: layers['layer_sorties'] != null
                        ? layers['layer_sorties']!.display
                        : false,
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_show,
                    icon: Icons.layers_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.displayAllLayers(),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_hide,
                    icon: Icons.layers_clear_rounded,
                    onTapFunction: () => mapKey.currentState?.hideAllLayers(),
                  ),
                  DividerUtils.getDrawerDivider(),
                  Container(
                    margin: EdgeInsets.only(bottom: 24, right: 16),
                    child: Text(
                      "© OpenStreetMap contributors",
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void onBottomNavigationBarTap(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      selectedPageIndex = index;
      switch (index) {
        case 0:
          appBarTitle = AppLocalizations.of(context)!.map;
          displayAppBar = true;
          break;
        case 1:
          displayAppBar = false;
          break;
        case 2:
          appBarTitle = AppLocalizations.of(context)!.contact;
          displayAppBar = true;
          break;
        default:
          throw UnimplementedError('No Widget for $index');
      }
    });
  }

  void updateState(Map<String, Layer> newLayers, MapType newMapType) {
    setState(() {
      mapType = newMapType;
      layers = newLayers;
    });
  }
}
