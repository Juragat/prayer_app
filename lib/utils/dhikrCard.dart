import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
// import 'package:auto_size_text/auto_size_text.dart';

class Dhikrcard extends StatelessWidget {
  final double width;
  final String title;
  final String bgImg;
  const Dhikrcard({
    super.key,
    required this.width,
    required this.title,
    required this.bgImg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 0.6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color.fromARGB(255, 183, 254, 255),const Color.fromARGB(255, 109, 180, 255)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),

      padding: const EdgeInsets.all(16),
      child: Center(
        child: Row(
          children: [
            Container(
              width: width * 0.3,
              height: width * 0.3,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/$bgImg"),
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AutoSizeText(
                title,
                style: const TextStyle(
                  height: 1,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                minFontSize: 8,
                maxFontSize: 22,
                maxLines: 2,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
