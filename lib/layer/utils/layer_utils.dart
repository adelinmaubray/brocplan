import 'dart:io';

import 'package:brocplan_flutter/layer/placemark.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:xml/xml.dart';

import '../layer.dart';

class LayerUtils {
  static kmlToLayer(XmlDocument kml, String kmlDirectoryPath) {

    final documentTag = kml.findAllElements('Document').first;

    final layerName = documentTag.getElement('name')?.text;
    if (layerName == null) {
      return;
    }

    final placeMarkTags = documentTag.findElements('Placemark');
    final List<PlaceMark> placeMarks = [];

    for (var placeMarkTag in placeMarkTags) {
      final name = placeMarkTag.getElement('name')?.text;
      if (name == null) {
        continue;
      }

      final description = placeMarkTag.getElement('description')?.text ?? '';

      final coordinates =
          placeMarkTag.findAllElements('coordinates').first.text;

      final position = LatLng(
        double.parse(coordinates.split(',').first),
        double.parse(coordinates.split(',')[1]),
      );

      final iconStyle = placeMarkTag.getElement('styleUrl')?.text;
      if (iconStyle == null) {
        continue;
      }

      final icon = documentTag
          .findAllElements('Style')
          .where((element) => element.getAttribute('id') == '${iconStyle.substring(1)}-normal')
          .first
          .findAllElements('href')
          .first
          .text;

      final iconFile = '$kmlDirectoryPath/$icon';

      placeMarks.add(PlaceMark(
        name: name,
        description: description,
        position: position,
        icon: File(iconFile),
      ));
    }

    return Layer(name: layerName, placeMarks: placeMarks);
  }
}
