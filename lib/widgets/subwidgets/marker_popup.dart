import 'package:brocplan/constants/colors.dart';
import 'package:brocplan/models/point_of_interest.dart';
import 'package:brocplan/widgets/subwidgets/pointer.dart';
import 'package:flutter/material.dart';

class MarkerPopup extends StatefulWidget {
  final PointOfInterest? pointOfInterest;

  const MarkerPopup(this.pointOfInterest, {super.key});

  @override
  State<StatefulWidget> createState() => _MarkerPopupState();
}

class _MarkerPopupState extends State<MarkerPopup> {
  @override
  Widget build(BuildContext context) {
    final pointOfInterest = widget.pointOfInterest;
    if (pointOfInterest == null) {
      return SizedBox.shrink();
    }

    final currentLang = Localizations.localeOf(context).languageCode;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          color: BrocplanColor.light,
          shadowColor: Colors.black,
          elevation: 5,
          child: Padding(
            padding: EdgeInsetsGeometry.all(10),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.70,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pointOfInterest.title[currentLang],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pointOfInterest.description[currentLang],
                    style: const TextStyle(fontSize: 14),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(0, -4),
          child: Align(alignment: Alignment.center, child: TrianglePointer()),
        ),
      ],
    );
  }
}
