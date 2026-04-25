import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  final double imageSize;
  final double textSize;
  final bool showText;
  final Color textColor;
  final FontWeight fontWeight;

  const BrandLogo({
    super.key,
    this.imageSize = 34,
    this.textSize = 22,
    this.showText = true,
    this.textColor = const Color(0xFF1E2A5A),
    this.fontWeight = FontWeight.w900,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(imageSize * 0.26),
          child: Image.asset(
            'assets/images/auto_care_logo.jpeg',
            width: imageSize,
            height: imageSize,
            fit: BoxFit.cover,
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Text(
            'Auto Care',
            style: TextStyle(
              fontSize: textSize,
              fontWeight: fontWeight,
              color: textColor,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ],
    );
  }
}
