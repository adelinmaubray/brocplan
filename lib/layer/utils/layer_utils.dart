import 'dart:io';

import 'package:brocplan_flutter/layer/placemark.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:xml/xml.dart';

import '../layer.dart';

class LayerUtils {
  static kmlToLayer(XmlDocument kml, String kmlDirectoryPath) {
    final documentTag = kml.findAllElements('Document').first;

    final layerName = documentTag.getElement('name')?.text;
    if (layerName == null) {
      return null;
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
        double.parse(coordinates.split(',')[1]),
        double.parse(coordinates.split(',')[0]),
      );

      final iconStyle = placeMarkTag.getElement('styleUrl')?.text;
      if (iconStyle == null) {
        continue;
      }

      final icon = documentTag
          .findAllElements('Style')
          .where((element) =>
              element.getAttribute('id') == '${iconStyle.substring(1)}-normal')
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

  static Future<Set<Marker>> layerToMarkers(Layer layer) async {
    final Set<Marker> markers = {};
    for (PlaceMark placeMark in layer.placeMarks) {
      markers.add(Marker(
        markerId: MarkerId('${layer.name}-${placeMark.name}'),
        infoWindow: InfoWindow(
          title: placeMark.name,
          snippet: placeMark.description,
        ),
        position: placeMark.position,
        icon: BitmapDescriptor.fromBytes(
            (await rootBundle.load(placeMark.icon.path)).buffer.asUint8List()),
      ));
    }

    return markers;
  }
}
