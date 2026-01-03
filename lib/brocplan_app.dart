import 'package:brocplan/models/category.dart';
import 'package:brocplan/utils/tiles_utils.dart';
import 'package:brocplan/widgets/subwidgets/list_tile_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants/colors.dart';
import 'l10n/intl.dart';
import 'models/map_type.dart';
import 'widgets/contact.dart';
import 'widgets/map_temp.dart';
import 'widgets/subwidgets/divider_utils.dart';
import 'widgets/webview.dart';

class BrocplanApp extends StatefulWidget {
  final List<Category> allCategories;

  const BrocplanApp({super.key, required this.allCategories});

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
  late List<Category> allCategories;
  late List<Category> categories;

  // GlobalKey of MapWidget
  final GlobalKey<MapState> mapKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    allCategories = widget.allCategories;
    categories = allCategories;
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = <Widget>[
      MapWidget(key: mapKey, categories: categories, mapType: mapType),
      const WebviewWidget(),
      ContactWidget(),
    ];

    return Scaffold(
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
        onTap: _onBottomNavigationBarTap,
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
              backgroundColor: BrocplanColor.drawer,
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
                    iconData: Icons.map_rounded,
                    isSelected: mapType == MapType.normal,
                    onTapFunction: () => _changeMapType(MapType.normal),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_satellite,
                    iconData: Icons.satellite_rounded,
                    isSelected: mapType == MapType.satellite,
                    onTapFunction: () => _changeMapType(MapType.satellite),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_eat,
                    iconData: Icons.list_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.displayList(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_add_marker,
                    iconData: Icons.add_location_alt_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.addMarker(context),
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_remove_markers,
                    iconData: Icons.location_off_rounded,
                    onTapFunction: () =>
                        mapKey.currentState?.removeMarkers(context),
                  ),
                  DividerUtils.getDrawerDivider(),
                  ...getDrawerCategories(
                    allCategories,
                    Localizations.localeOf(context).languageCode,
                    _categoryTapped,
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_show,
                    iconData: Icons.layers_rounded,
                    onTapFunction: _displayAllLayers,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_hide,
                    iconData: Icons.layers_clear_rounded,
                    onTapFunction: _hideAllLayers,
                  ),
                  DividerUtils.getDrawerDivider(),
                  Container(
                    margin: EdgeInsets.only(bottom: 24, right: 16),
                    child: Text(
                      getTitlesAttribution(mapType),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _onBottomNavigationBarTap(int index) {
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

  void _changeMapType(MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
    setState(() {
      mapType = newMapType;
    });
  }

  void _categoryTapped(String categoryId) {
    HapticFeedback.lightImpact();
    final tappedCategory = allCategories.firstWhere(
      (cat) => cat.id == categoryId,
    );
    tappedCategory.displayOnMap = !tappedCategory.displayOnMap;
    _setCategories();
  }

  void _displayAllLayers() {
    HapticFeedback.lightImpact();
    for (var category in allCategories) {
      category.displayOnMap = true;
    }
    _setCategories();
  }

  void _hideAllLayers() {
    HapticFeedback.lightImpact();
    for (var category in allCategories) {
      category.displayOnMap = false;
    }
    _setCategories();
  }

  void _setCategories() {
    setState(() {
      categories = widget.allCategories
          .where((category) => category.displayOnMap)
          .toList();
    });
  }
}
