import 'package:flutter/material.dart';

class AeroBackdrop extends StatelessWidget {
  const AeroBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF4A8),
            Color(0xFFC8F47A),
            Color(0xFF72DEA4),
            Color(0xFF7DE7FF),
            Color(0xFF4EB4F5),
          ],
          stops: [0, 0.24, 0.5, 0.76, 1],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}
