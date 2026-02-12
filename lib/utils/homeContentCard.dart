import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
// import 'package:auto_size_text/auto_size_text.dart';

class homeContentCard extends StatelessWidget {
  final double width;
  final String title;
  final int? index;
  final Color textColor;
  final Color bgColor;

  const homeContentCard({
    super.key,
    required this.width,
    required this.title,
    required this.index,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    var colors = Colors.transparent;
    final ColorScheme cs = Theme.of(context).colorScheme;
    var icon = (Icons.start);
    if (index == 1) {
      // colors = Color.fromARGB(255, 141, 255, 238);
      colors = Color.fromARGB(255, 255, 115, 115);
      icon = (Icons.favorite);
    }
    if (index == 2) {
      // colors = Color.fromARGB(255, 148, 255, 191);
      colors = Color.fromARGB(255, 0, 255, 102);
      icon = (Icons.book);
    }
    if (index == 3) {
      // colors = Color.fromARGB(255, 147, 255, 255);
      colors = Color.fromARGB(255, 42, 255, 255);
      icon = (Icons.people_alt);
    }
    if (index == 4) {
      // colors = Color.fromARGB(255, 255, 184, 247);
      colors = Color.fromARGB(255, 255, 182, 37);
      icon = (Icons.other_houses);
    }
    if (index == 0) {
      return SizedBox(width: 0, height: 0);
    }
    // colors = [
    //   Color.fromARGB(255, 147, 255, 255),
    //   Color.fromARGB(255, 145, 255, 101),
    // ];
    // colors = Color.fromARGB(255, 156, 204, 255);

    return SizedBox(
      child: Container(
        decoration: BoxDecoration(
          // gradient: LinearGradient(
          //   colors: colors, // blue to purple
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(9),
        child: Center(
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: colors),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AutoSizeText(
                  title,
                  style: TextStyle(
                    height: 1,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  minFontSize: 8,
                  maxFontSize: 18,
                  maxLines: 2,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
