import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

class prayerTimeCard extends StatelessWidget {
  final double width;
  final String label;
  final String date;

  const prayerTimeCard({
    super.key,
    required this.width,
    required this.label,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final widgetWidth = width * 0.25;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(100), // 👈 This sets the "color"
            borderRadius: BorderRadius.circular(
              16,
            ), // 👈 Important for matching ClipRRect

          ),
          // Removed invalid parameter 'bordercolor'
          width: widgetWidth,
          height: widgetWidth,
          // padding: const EdgeInsets.all(16?),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: widgetWidth * 0.2),
              AutoSizeText(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.normal,
                ),
                maxLines: 1,
                minFontSize: 8,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: widgetWidth * 0.025),
              AutoSizeText(
                date,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widgetWidth * 0.25,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                minFontSize: 8,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      
    );
  }
}
