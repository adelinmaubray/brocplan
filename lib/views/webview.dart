import 'package:flutter/material.dart';

class WebviewWidget extends StatelessWidget {
  const WebviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.web_outlined,
        size: 150,
      ),
    );
  }
}
