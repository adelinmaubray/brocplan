import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('nl')
  ];

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Brocplan'**
  String get title;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @map_poi_updated.
  ///
  /// In en, this message translates to:
  /// **'Point of interest updated'**
  String get map_poi_updated;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @contact_email_subject.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get contact_email_subject;

  /// No description provided for @contact_email_issue.
  ///
  /// In en, this message translates to:
  /// **'Impossible to create a new email'**
  String get contact_email_issue;

  /// No description provided for @contact_phone_issue.
  ///
  /// In en, this message translates to:
  /// **'Impossible to call the phone number'**
  String get contact_phone_issue;

  /// No description provided for @contact_web_issue.
  ///
  /// In en, this message translates to:
  /// **'Impossible to open the website'**
  String get contact_web_issue;

  /// No description provided for @contact_instagram_issue.
  ///
  /// In en, this message translates to:
  /// **'Impossible to open Instagram'**
  String get contact_instagram_issue;

  /// No description provided for @contact_facebook_issue.
  ///
  /// In en, this message translates to:
  /// **'Impossible to open Facebook'**
  String get contact_facebook_issue;

  /// No description provided for @menu_roadmap.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get menu_roadmap;

  /// No description provided for @menu_satellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get menu_satellite;

  /// No description provided for @menu_eat.
  ///
  /// In en, this message translates to:
  /// **'To eat'**
  String get menu_eat;

  /// No description provided for @menu_eat_click.
  ///
  /// In en, this message translates to:
  /// **'Click on a place to show it'**
  String get menu_eat_click;

  /// No description provided for @menu_add_marker.
  ///
  /// In en, this message translates to:
  /// **'Add a marker'**
  String get menu_add_marker;

  /// No description provided for @menu_remove_markers.
  ///
  /// In en, this message translates to:
  /// **'Remove all markers'**
  String get menu_remove_markers;

  /// No description provided for @menu_tents.
  ///
  /// In en, this message translates to:
  /// **'Tents'**
  String get menu_tents;

  /// No description provided for @menu_food_trucks.
  ///
  /// In en, this message translates to:
  /// **'Food Trucks'**
  String get menu_food_trucks;

  /// No description provided for @menu_parkings.
  ///
  /// In en, this message translates to:
  /// **'Parkings'**
  String get menu_parkings;

  /// No description provided for @menu_toilets.
  ///
  /// In en, this message translates to:
  /// **'Toilets'**
  String get menu_toilets;

  /// No description provided for @menu_rescue.
  ///
  /// In en, this message translates to:
  /// **'Rescue Squad'**
  String get menu_rescue;

  /// No description provided for @menu_info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get menu_info;

  /// No description provided for @menu_entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get menu_entries;

  /// No description provided for @menu_exits.
  ///
  /// In en, this message translates to:
  /// **'Exists'**
  String get menu_exits;

  /// No description provided for @menu_activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get menu_activities;

  /// No description provided for @menu_show.
  ///
  /// In en, this message translates to:
  /// **'Display all layers'**
  String get menu_show;

  /// No description provided for @menu_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide all layers'**
  String get menu_hide;

  /// No description provided for @add_marker_popup_title.
  ///
  /// In en, this message translates to:
  /// **'What is the name of your pin ?'**
  String get add_marker_popup_title;

  /// No description provided for @location_activate.
  ///
  /// In en, this message translates to:
  /// **'Please activate the location !'**
  String get location_activate;

  /// No description provided for @location_accept_marker.
  ///
  /// In en, this message translates to:
  /// **'Please activate and accept the location to add a marker'**
  String get location_accept_marker;

  /// No description provided for @location_accept_all_functionalities.
  ///
  /// In en, this message translates to:
  /// **'Please enable location to enjoy all features'**
  String get location_accept_all_functionalities;

  /// No description provided for @internet_connection.
  ///
  /// In en, this message translates to:
  /// **'Please connect to the Internet to enjoy all the features'**
  String get internet_connection;

  /// No description provided for @ftp_connection.
  ///
  /// In en, this message translates to:
  /// **'Impossible to establish connection with the server'**
  String get ftp_connection;

  /// No description provided for @ftp_download.
  ///
  /// In en, this message translates to:
  /// **'Error downloading the update'**
  String get ftp_download;

  /// No description provided for @ftp_disconnection.
  ///
  /// In en, this message translates to:
  /// **'Error during the server disconnection'**
  String get ftp_disconnection;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
