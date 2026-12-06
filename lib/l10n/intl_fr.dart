// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'intl.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get title => 'Brocplan';

  @override
  String get map => 'Carte';

  @override
  String get booking => 'Réservation';

  @override
  String get contact => 'Contact';

  @override
  String get contact_email_subject => 'Demande d\'information';

  @override
  String get contact_email_issue => 'Impossible de créer un nouvel email';

  @override
  String get contact_phone_issue => 'Impossible de composer le numéro';

  @override
  String get contact_web_issue => 'Impossible d\'ouvrir le site web';

  @override
  String get contact_instagram_issue => 'Impossible d\'ouvrir Instagram';

  @override
  String get contact_facebook_issue => 'Impossible d\'ouvrir Facebook';

  @override
  String get menu_search_spot => 'Rechercher n° emplacement';

  @override
  String get menu_roadmap => 'Carte';

  @override
  String get menu_satellite => 'Satellite';

  @override
  String get menu_eat => 'Se restaurer';

  @override
  String get menu_eat_click => 'Cliquer sur un endroit pour l\'afficher';

  @override
  String get menu_add_marker => 'Ajouter un repère';

  @override
  String get menu_remove_markers => 'Supprimer les repères';

  @override
  String get menu_show => 'Afficher toutes les catégories';

  @override
  String get menu_hide => 'Cacher toutes les catégories';

  @override
  String get poi_refreshed => 'Points d\'intérêts mis à jour';

  @override
  String get add_marker_popup_title => 'Quel est le nom de votre pin ?';

  @override
  String get location_activate => 'Veuillez activer la localisation !';

  @override
  String get location_accept_marker =>
      'Veuillez activer et accepter la localisation pour ajouter un point';

  @override
  String get location_accept_all_functionalities =>
      'Veuillez autoriser la localisation afin de profiter de toutes les fonctionnalités';

  @override
  String get internet_connection =>
      'Veuillez vous connecter à Internet afin de profiter de toutes les fonctionnalités';

  @override
  String get spot_not_found => 'L\'emplacement n\'existe pas';

  @override
  String get server_unreachable =>
      'Le serveur est injoignable, les données sauvegardées sont affichées';

  @override
  String get server_error =>
      'Le serveur a renvoyé une erreur, les données sauvegardées sont affichées';

  @override
  String get route_unavailable => 'Itinéraire indisponible pour le moment';

  @override
  String get tiles_unavailable => 'Le fond de carte ne peut pas être chargé';

  @override
  String get startup_error => 'L\'application n\'a pas pu démarrer';

  @override
  String get startup_error_retry => 'Réessayer';

  @override
  String get spot => 'Emplacement n°';

  @override
  String get settings => 'Paramètres';

  @override
  String get ok => 'Ok';

  @override
  String get cancel => 'Annuler';
}
