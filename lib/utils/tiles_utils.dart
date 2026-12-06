import 'package:brocplan/models/map_type.dart';

String getTilesUrlTemplate(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return 'https://event.is-very-good.org/brocvation/osm-tiles/tile/{z}/{x}/{y}.png';
      // return 'https://event.is-very-good.org/acceptance/osm-tiles/tile/{z}/{x}/{y}.png';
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

// own OSM server renders 1024px tiles (renderd TILESIZE=1024) up to z20
int getTileDimension(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return 1024;
    case MapType.satellite:
      return 256;
  }
}

// map zoom N → server tile N-2 for 1024px tiles (-((1024 / 256) - 1))
double getZoomOffset(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return -2.0;
    case MapType.satellite:
      return 0.0;
  }
}

// clamped before zoomOffset is applied → own server is asked for z ≤ 20
int getMaxNativeZoom(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return 22;
    case MapType.satellite:
      return 19;
  }
}
