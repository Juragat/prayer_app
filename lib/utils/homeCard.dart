import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
// import 'package:auto_size_text/auto_size_text.dart';

class HomeCard extends StatelessWidget {
  final double width;
  final String title;
  final String bgImg;
  final bool quran;
  const HomeCard({
    super.key,
    required this.width,
    required this.title,
    required this.bgImg,
    required this.quran,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 0.5,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: quran == true ? const Color.fromARGB(255, 123, 213, 255) : null,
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
                  color: Colors.black,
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
