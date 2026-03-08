import 'package:brocplan/models/map_type.dart';

String getTilesUrlTemplate(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return 'https://event.is-very-good.org/brocvation/osm-tiles/tile/{z}/{x}/{y}.png';
    // return 'https://tile.openstreetmap.be/osmbe/{z}/{x}/{y}.png';
    // return 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
    case MapType.satellite:
      return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  }
}

String getTitlesAttribution(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return '© OpenStreetMap contributors';
    case MapType.satellite:
      return 'Powered by Esri';
  }
}
