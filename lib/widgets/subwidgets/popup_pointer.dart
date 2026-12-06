import 'package:brocplan/constants/colors.dart';
import 'package:material_ui/material_ui.dart';

class PopupTrianglePointer extends StatelessWidget {
  const PopupTrianglePointer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(10, 5),
      painter: TrianglePainter(color: BrocplanColor.light),
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
