enum MapType {
  // own OSM server only serves tiles up to z18 → map zoom 20 with zoomOffset -2;
  // higher zooms (up to 22) overzoom the last native tiles to stay sharp
  normal(22.0, 20),
  satellite(19.0, 19);

  const MapType(this.maxZoom, this.maxNativeZoom);

  /// Highest zoom the user can reach on the map.
  final double maxZoom;

  /// Highest zoom for which tiles are requested (before `zoomOffset`).
  final int maxNativeZoom;
}
