import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:xml/xml.dart';

import '../layer/layer.dart';
import '../layer/placemark.dart';
import 'marker_utils.dart';

class LayerUtils {
  static Future<Layer> extractOneLayerFromKmzFile(
      String localPath, String layerName, File kmzFile) async {
    // Unzip the KMZ file
    final Directory kmlDirectory = Directory("$localPath/$layerName");
    final zipFile = kmzFile
        .copySync('${kmzFile.path.substring(0, kmzFile.path.length - 3)}zip');

    await extractFileToDisk(zipFile.path, kmlDirectory.path);

    // Get the KML file
    final String kmlDirectoryPath = kmlDirectory.path;
    final File kmlFile = File('$kmlDirectoryPath/doc.kml');
    final XmlDocument kmlDocument =
        XmlDocument.parse(kmlFile.readAsStringSync());

    return LayerUtils.kmlToLayer(kmlDocument, kmlDirectoryPath);
  }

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

  static Future<Set<Marker>> layerToMarkers(
    Layer layer,
    void Function(LatLng)? onTap,
  ) async {
    if (!layer.display) {
      return {};
    }

    final Set<Marker> markers = {};
    for (PlaceMark placeMark in layer.placeMarks) {
      markers.add(
        Marker(
          markerId:
              MarkerId('${layer.name}-${placeMark.name}-${const Uuid().v4()}'),
          infoWindow: InfoWindow(
            title: placeMark.name,
            snippet: placeMark.description,
          ),
          position: placeMark.position,
          icon: BitmapDescriptor.fromBytes(await placeMark.icon.readAsBytes()),
          onTap: () => MarkerUtils.markerTapped(onTap, placeMark.position),
        ),
      );
    }

    return markers;
  }

  static bool equals(
    Map<String, Layer> mapLayers1,
    Map<String, Layer> mapLayers2,
  ) {
    // Check if the length is the same
    if (mapLayers1.length != mapLayers2.length) {
      return false;
    }

    // for each layer
    for (MapEntry<String, Layer> item in mapLayers1.entries) {

      // Check that the layer exists
      Layer? layer2 =  mapLayers2[item.key];
      if (layer2 == null) {
        return false;
      }

      Layer layer1 = item.value;

      // Check is the layer is equals ('==' is override)
      if (layer1 != layer2) {
        return false;
      }
    }

    return true;
  }
}
