import 'package:brocplan/config/backend_config.dart';
import 'package:brocplan/models/map_type.dart';

String getTilesUrlTemplate(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return BackendConfig.osmTileUrlTemplate;
    case MapType.satellite:
      return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  }
}

String getTilesAttribution(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return '© OpenStreetMap contributors';
    case MapType.satellite:
      return 'Powered by Esri';
  }
}

// own OSM server renders 1024px tiles (rendered TILESIZE=1024) up to z18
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

// clamped before zoomOffset is applied → own server is asked for z ≤ 18
// (20 - 2); beyond that, tiles are overzoomed instead of requested (404)
int getMaxNativeZoom(MapType mapType) => mapType.maxNativeZoom;
