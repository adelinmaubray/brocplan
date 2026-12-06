enum MapType {
  normal(22.0),
  satellite(19.0);

  const MapType(this.maxZoom);

  final double maxZoom;
}
