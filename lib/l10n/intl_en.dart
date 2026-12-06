// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'intl.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Brocplan';

  @override
  String get map => 'Map';

  @override
  String get booking => 'Booking';

  @override
  String get contact => 'Contact';

  @override
  String get contact_email_subject => 'Information';

  @override
  String get contact_email_issue => 'Impossible to create a new email';

  @override
  String get contact_phone_issue => 'Impossible to call the phone number';

  @override
  String get contact_web_issue => 'Impossible to open the website';

  @override
  String get contact_instagram_issue => 'Impossible to open Instagram';

  @override
  String get contact_facebook_issue => 'Impossible to open Facebook';

  @override
  String get menu_search_spot => 'Search spot number';

  @override
  String get menu_roadmap => 'Roadmap';

  @override
  String get menu_satellite => 'Satellite';

  @override
  String get menu_eat => 'To eat';

  @override
  String get menu_eat_click => 'Click on a place to show it';

  @override
  String get menu_add_marker => 'Add a marker';

  @override
  String get menu_remove_markers => 'Remove all markers';

  @override
  String get menu_show => 'Display all layers';

  @override
  String get menu_hide => 'Hide all layers';

  @override
  String get poi_refreshed => 'Points of interest refreshed';

  @override
  String get add_marker_popup_title => 'What is the name of your pin ?';

  @override
  String get location_activate => 'Please activate the location !';

  @override
  String get location_accept_marker =>
      'Please activate and accept the location to add a marker';

  @override
  String get location_accept_all_functionalities =>
      'Please enable location to enjoy all features';

  @override
  String get internet_connection =>
      'Please connect to the Internet to enjoy all the features';

  @override
  String get spot_not_found => 'Spot does not exist';

  @override
  String get server_unreachable =>
      'The server cannot be reached, saved data is displayed';

  @override
  String get server_error =>
      'The server returned an error, saved data is displayed';

  @override
  String get route_unavailable => 'Route unavailable at the moment';

  @override
  String get tiles_unavailable => 'The map background cannot be loaded';

  @override
  String get startup_error => 'The application could not start';

  @override
  String get startup_error_retry => 'Retry';

  @override
  String get spot => 'Spot n°';

  @override
  String get settings => 'Settings';

  @override
  String get ok => 'Ok';

  @override
  String get cancel => 'Cancel';
}
