import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/widgets/subwidgets/popup_pointer.dart';
import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class MarkerPopup extends StatefulWidget {
  final PointOfInterest? pointOfInterest;
  final String? text;
  final num? distance;

  const MarkerPopup({
    super.key,
    this.pointOfInterest,
    this.text,
    this.distance,
  });

  @override
  State<StatefulWidget> createState() => _MarkerPopupState();
}

class _MarkerPopupState extends State<MarkerPopup> {
  @override
  Widget build(BuildContext context) {
    final pointOfInterest = widget.pointOfInterest;
    final text = widget.text;
    final distance = widget.distance;
    if (pointOfInterest == null && text == null) {
      return SizedBox.shrink();
    }

    final currentLang = Localizations.localeOf(context).languageCode;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.width * 0.7,
          ),
          child: IntrinsicWidth(
            child: Card(
              color: BrocplanColor.light,
              shadowColor: Colors.black,
              elevation: 5,
              child: Padding(
                padding: EdgeInsetsGeometry.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            pointOfInterest != null
                                ? pointOfInterest.title[currentLang]
                                : (text ?? ''),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (distance != null) ...[
                          const SizedBox(width: 12),
                          Text(
                            distance >= 1000
                                ? '${(distance / 1000).toStringAsFixed(1)} km'
                                : '${distance.toStringAsFixed(0)} m',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (pointOfInterest != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        pointOfInterest.description[currentLang],
                        style: const TextStyle(fontSize: 14),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(0, -4),
          child: Align(
            alignment: Alignment.center,
            child: PopupTrianglePointer(),
          ),
        ),
      ],
    );
  }
}
