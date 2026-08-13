import 'package:flutter/material.dart';

class AppZoomWrapper extends StatelessWidget {
  final Widget child;
  final double scale;

  const AppZoomWrapper({super.key, required this.child, this.scale = 0.75});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 600) {
      return FractionallySizedBox(
        widthFactor: 1 / scale,
        heightFactor: 1 / scale,
        child: Transform.scale(
          scale: scale,
          child: child,
        ),
      );
    }
    return child;
  }
}
