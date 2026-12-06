import 'dart:convert';

import 'package:brocplan/models/category.dart';
import 'package:brocplan/models/personal_marker.dart';
import 'package:brocplan/utils/http_utils.dart';
import 'package:brocplan/utils/location_utils.dart';
import 'package:brocplan/utils/snackbar_utils.dart';
import 'package:brocplan/utils/tiles_utils.dart';
import 'package:brocplan/widgets/subwidgets/list_tile_utils.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'constants/colors.dart';
import 'l10n/intl.dart';
import 'models/map_type.dart';
import 'widgets/contact.dart';
import 'widgets/map.dart';
import 'widgets/subwidgets/divider_utils.dart';
import 'widgets/webview.dart';

class BrocplanApp extends StatefulWidget {
  /// Categories to display immediately (cached or bundled). The server is
  /// queried in the background once the widget is shown.
  final List<Category> allCategories;

  const BrocplanApp({super.key, required this.allCategories});

  @override
  BrocplanAppState createState() => BrocplanAppState();
}

class BrocplanAppState extends State<BrocplanApp>
    with SingleTickerProviderStateMixin {
  // Widgets
  int selectedPageIndex = 0;
  String? appBarTitle;
  bool displayAppBar = true;

  // Element for drawer menu
  MapType mapType = MapType.normal;
  late List<Category> allCategories;
  late List<Category> categories;

  // GlobalKey of MapWidget
  final GlobalKey<MapState> mapState = GlobalKey();

  // SharedPreferences
  late SharedPreferences sharedPreferences;
  static const String sharedPreferenceMarkersKey = 'personal_markers';
  late List<PersonalMarker> personalMarkers = [];

  // text inputs
  final TextEditingController spotSearchController = TextEditingController();
  final TextEditingController personalMarkerController =
      TextEditingController();

  // Utils
  SnackBarUtils get snackBarUtils => SnackBarUtils(context);

  // Refresh button animation
  late AnimationController _animationController;
  late Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    allCategories = widget.allCategories;
    categories = allCategories;

    _getSavedPersonalMarkers();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _rotation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    _refreshCategoriesInBackground();
  }

  /// Startup displays cached data at once; the server is queried afterwards
  /// and the UI updated only if it answers. Otherwise the user is told what
  /// happened, without blocking anything.
  Future<void> _refreshCategoriesInBackground() async {
    final result = await HttpUtils.getCategories();
    if (!mounted) return;

    if (result.status == FetchStatus.online) {
      final refreshedCategories = Category.preserveMapVisibility(
        result.categories,
        allCategories,
      );
      setState(() {
        allCategories = refreshedCategories;
        categories = refreshedCategories
            .where((category) => category.displayOnMap)
            .toList();
      });
    } else {
      snackBarUtils.openSnackBar(_statusMessage(result.status));
    }
  }

  String? _statusMessage(FetchStatus status) {
    final localization = AppLocalizations.of(context);
    return switch (status) {
      FetchStatus.online => null,
      FetchStatus.offline => localization?.internet_connection,
      FetchStatus.unreachable ||
      FetchStatus.timeout => localization?.server_unreachable,
      FetchStatus.serverError => localization?.server_error,
    };
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = <Widget>[
      MapWidget(
        key: mapState,
        mapType: mapType,
        categories: categories,
        personalMarkers: personalMarkers,
      ),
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
            label: AppLocalizations.of(context)?.map,
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.web_rounded),
            label: AppLocalizations.of(context)?.booking,
            backgroundColor: BrocplanColor.primary,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.info_outline_rounded),
            label: AppLocalizations.of(context)?.contact,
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
                  TextField(
                    controller: spotSearchController,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)?.menu_search_spot,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: BrocplanColor.secondary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    cursorColor: BrocplanColor.secondary,
                    onSubmitted: _searchSpot,
                  ),
                  DividerUtils.getDrawerDivider(),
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
                    onTapFunction: _displayList,
                  ),
                  DividerUtils.getDrawerDivider(),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_add_marker,
                    iconData: Icons.add_location_alt_rounded,
                    onTapFunction: _addPersonalMarker,
                  ),
                  getDrawerListTile(
                    text: AppLocalizations.of(context)!.menu_remove_markers,
                    iconData: Icons.location_off_rounded,
                    onTapFunction: _removePersonalMarkers,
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
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RotationTransition(
                          turns: _rotation,
                          child: IconButton(
                            icon: Icon(Icons.cached_rounded),
                            onPressed: _refreshPoi,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            getTitlesAttribution(mapType),
                            textAlign: TextAlign.end,
                            maxLines: 2,
                          ),
                        ),
                      ],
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
          appBarTitle = AppLocalizations.of(context)?.map;
          displayAppBar = true;
          break;
        case 1:
          displayAppBar = false;
          break;
        case 2:
          appBarTitle = AppLocalizations.of(context)?.contact;
          displayAppBar = true;
          break;
        default:
          throw UnimplementedError('No Widget for $index');
      }
    });
  }

  void _getSavedPersonalMarkers() async {
    // Get the previously saved markers
    sharedPreferences = await SharedPreferences.getInstance();
    final retrievedMarkers = sharedPreferences.getStringList(
      sharedPreferenceMarkersKey,
    );

    final List<PersonalMarker> markers = retrievedMarkers == null
        ? []
        : retrievedMarkers
              .map((marker) => PersonalMarker.fromJson(jsonDecode(marker)))
              .toList();

    _setPersonalMarkers(markers, saving: false);
  }

  void _changeMapType(MapType newMapType) {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
    setState(() {
      mapType = newMapType;
    });
  }

  void _displayList() {
    HapticFeedback.lightImpact();

    snackBarUtils.openSnackBar(AppLocalizations.of(context)?.menu_eat_click);

    final pointsOfInterest = allCategories
        .where((category) => category.displayInListView)
        .expand((category) => category.pointsOfInterests)
        .toList();

    final currentLang = Localizations.localeOf(context).languageCode;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      // should dialog be dismissed when tapped outside
      barrierLabel: "Modal",
      // label for barrier
      pageBuilder: (_, _, _) => Scaffold(
        appBar: AppBar(
          backgroundColor: BrocplanColor.light,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(
            AppLocalizations.of(context)!.menu_eat,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.black,
            statusBarIconBrightness: Brightness.light, // Android
            statusBarBrightness: Brightness.light, // iOS
          ),
        ),
        backgroundColor: BrocplanColor.light,
        body: Container(
          padding: const EdgeInsets.all(20),
          child: ListView.separated(
            separatorBuilder: (context, _) =>
                const Divider(thickness: 1.5, height: 25),
            itemCount: pointsOfInterest.length,
            itemBuilder: (context, index) => ListTile(
              dense: true,
              title: Text(
                pointsOfInterest[index].title[currentLang],
                style: const TextStyle(
                  color: BrocplanColor.secondary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                pointsOfInterest[index].description[currentLang],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => _foodTruckTapped(index),
            ),
          ),
        ),
      ),
    );
  }

  void _categoryTapped(String categoryId) {
    HapticFeedback.lightImpact();
    mapState.currentState?.clearRoute();
    final tappedCategory = allCategories.firstWhere(
      (cat) => cat.id == categoryId,
    );
    tappedCategory.displayOnMap = !tappedCategory.displayOnMap;
    _setCategories();
  }

  void _foodTruckTapped(int index) {
    HapticFeedback.lightImpact();
    mapState.currentState?.clearRoute();

    for (var category in allCategories) {
      category.displayOnMap = category.displayInListView;
    }

    _setCategories();

    final foodTruck = allCategories
        .where((category) => category.displayInListView)
        .expand((category) => category.pointsOfInterests)
        .toList()[index];

    mapState.currentState?.selectMarker(foodTruck);

    Navigator.pop(context);
    Navigator.pop(context);
  }

  Future<void> _addPersonalMarker() async {
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    if (!context.mounted) {
      return;
    }

    final granted = await LocationUtils.askForLocationPermission(context);
    if (!mounted) return;

    if (granted) {
      _showFullScreenDialog(context);
    } else {
      snackBarUtils.openSnackBar(
        AppLocalizations.of(context)?.location_accept_marker,
      );
    }
  }

  void _removePersonalMarkers() {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
    mapState.currentState?.clearRoute();
    _setPersonalMarkers([]);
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
    mapState.currentState?.clearRoute();
    _setCategories();
  }

  Future<void> _refreshPoi() async {
    _animationController.repeat();

    final result = await HttpUtils.getCategories();
    if (!mounted) return;

    if (result.status == FetchStatus.online) {
      final refreshedCategories = Category.preserveMapVisibility(
        result.categories,
        allCategories,
      );
      setState(() {
        allCategories = refreshedCategories;
        categories = refreshedCategories
            .where((category) => category.displayOnMap)
            .toList();
      });
      snackBarUtils.openSnackBar(
        AppLocalizations.of(context)?.poi_refreshed,
        duration: 3,
      );
    } else {
      // keep what is displayed and say why it was not refreshed
      snackBarUtils.openSnackBar(_statusMessage(result.status));
    }

    Navigator.pop(context);
    _animationController.stop();
    _animationController.reset();
  }

  void _showFullScreenDialog(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      useSafeArea: true,
      builder: (context) => AlertDialog(
        backgroundColor: BrocplanColor.light,
        title: Text(
          localization.add_marker_popup_title,
          style: const TextStyle(color: BrocplanColor.secondary),
        ),
        content: TextField(
          controller: personalMarkerController,
          autofocus: true,
          cursorColor: BrocplanColor.secondary,
          decoration: const InputDecoration(
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: BrocplanColor.secondary),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text(
              localization.cancel.toUpperCase(),
              style: const TextStyle(color: BrocplanColor.secondary),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              personalMarkerController.text = '';
            },
          ),
          TextButton(
            child: Text(
              localization.ok.toUpperCase(),
              style: const TextStyle(color: BrocplanColor.secondary),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
              _createPersonalMarker();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _createPersonalMarker() async {
    final currentLocation = await Geolocator.getCurrentPosition();

    final marker = PersonalMarker(
      id: ValueKey(Uuid().v4()),
      title: personalMarkerController.text,
      coordinates: LatLng(currentLocation.latitude, currentLocation.longitude),
    );

    final allPersonalMarkers = [...personalMarkers, marker];
    _setPersonalMarkers(allPersonalMarkers);

    personalMarkerController.text = '';
  }

  void _setPersonalMarkers(List<PersonalMarker> markers, {saving = true}) {
    if (saving) {
      final List<String> encodedMarkers = markers
          .map((marker) => jsonEncode(marker.toJson()))
          .toList();
      sharedPreferences.setStringList(
        sharedPreferenceMarkersKey,
        encodedMarkers,
      );
    }

    mapState.currentState?.unselectMarker();
    setState(() {
      personalMarkers = markers;
    });
  }

  void _setCategories() {
    mapState.currentState?.unselectMarker();
    setState(() {
      categories = allCategories
          .where((category) => category.displayOnMap)
          .toList();
    });
  }

  void _searchSpot(String spotNumber) async {
    if (spotNumber.isEmpty) return;

    spotSearchController.text = '';
    HapticFeedback.lightImpact();
    Navigator.pop(context);

    final response = await HttpUtils.getSpot(spotNumber);
    if (!mounted) return;

    if (response.status != FetchStatus.online) {
      snackBarUtils.openSnackBar(_statusMessage(response.status));
      return;
    }

    final spot = response.spot;
    if (spot == null) {
      snackBarUtils.openSnackBar(AppLocalizations.of(context)?.spot_not_found);
      return;
    }

    final spotMarker = PersonalMarker(
      id: ValueKey(Uuid().v4()),
      title: AppLocalizations.of(context)!.spot + spot.spotNumber,
      coordinates: LatLng(
        spot.coordinates.latitude,
        spot.coordinates.longitude,
      ),
    );

    final allPersonalMarkers = [...personalMarkers, spotMarker];
    _setPersonalMarkers(allPersonalMarkers);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapState.currentState?.clearRoute();
      mapState.currentState?.selectMarker(spotMarker);
    });
  }
}
