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

String getTitlesAttribution(MapType mapType) {
  switch (mapType) {
    case MapType.normal:
      return '© OpenStreetMap contributors';
    case MapType.satellite:
      return 'Powered by Esri';
  }
}
