import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:the_app/utils/homeContentCard.dart';
import '../models/models.dart';
import 'package:the_app/utils/quranCard.dart';
import 'package:the_app/utils/hadithCard.dart';
import 'package:the_app/utils/salahCard.dart';
import 'package:the_app/utils/dhikrCard.dart';
// No Hive for theme here; use Theme.of(context)

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => HomeContentState();
}

class HomeContentState extends State<HomeContent> {
  @override
  void initState() {
    super.initState();
    // Initial values will be set in build via current Theme
  }

  // Color.fromARGB(255, 39, 53, 68)
  //

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    var screenWidth = MediaQuery.of(context).size.width;
    double resNum = 2;
    var responsiveWidth = screenWidth;
    if (screenWidth > 450 || !isPortrait) {
      responsiveWidth = responsiveWidth * 0.7;
      resNum = 3;
    }
    if (screenWidth > 750 && !isPortrait) {
      responsiveWidth = responsiveWidth * 0.5;
    }
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    return Column(
      children: [
        Container(
          width: responsiveWidth * 0.90,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: colorScheme.onSecondary,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 0,
                blurRadius: 5,
              ),
            ],
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              top: 8.0,
              bottom: 16.0,
              right: 16.0,
              left: 16.0,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: AutoSizeText(
                    "Исламын ухагдахуун",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    minFontSize: 18,
                    maxFontSize: 22,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 16),
                GridView.builder(
                  padding: EdgeInsets.all(0),
                  shrinkWrap:
                      true, // important if used inside scrollable parent
                  physics:
                      NeverScrollableScrollPhysics(), // disables inner scroll
                  itemCount: mockCategories.length - 1,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        2, // or use crossAxisCount based on screen width
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio:
                        resNum, // tweak this to control shape of cards
                  ),
                  itemBuilder: (context, index) {
                    final category = mockCategories[index + 1];
                    return GestureDetector(
                      onTap: () {
                        GoRouter.of(context).push('/links', extra: category);
                      },
                      child: homeContentCard(
                        width: 0,
                        title: category.title,
                        index: index + 1,
                        textColor: colorScheme.onSurface,
                        bgColor: colorScheme.onSecondary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 15),
        SizedBox(
          width: responsiveWidth * 0.90,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).push('/quran');
                },
                child: Qurancard(
                  width: responsiveWidth * 0.44,
                  title: 'Quran sudar',
                  bgImg: 'quran-white.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).push('/hadith');
                },
                child: Hadithcard(
                  width: responsiveWidth * 0.44,
                  title: 'Hadisuud',
                  bgImg: 'hadith-white.png',
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: responsiveWidth * 0.02),
        SizedBox(
          width: responsiveWidth * 0.90,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).push('/salah');
                },
                child: SalahCard(
                  width: responsiveWidth * 0.44,
                  title: 'Salah',
                  bgImg: 'salah.png',
                ),
              ),
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).push('/dhikr');
                },
                child: Dhikrcard(
                  width: responsiveWidth * 0.44,
                  title: 'Dua and dhikrs',
                  bgImg: 'dua.png',
                ),
              ),
            ],
          ),
        ),

        // SizedBox(height: 8),
        SizedBox(height: 15),

        Container(
          width: responsiveWidth * 0.90,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 0,
                blurRadius: 5,
              ),
            ],
            // Color.fromARGB(255, 111, 190, 255)
            color: const Color.fromARGB(255, 111, 224, 255),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              top: 8.0,
              bottom: 16.0,
              right: 16.0,
              left: 16.0,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: AutoSizeText(
                    "Ayah of the day",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    minFontSize: 18,
                    maxFontSize: 22,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(height: 6),
                AutoSizeText(
                  "وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ ۖ فَلْيَسْتَجِيبُوا لِي وَلْيُؤْمِنُوا بِي لَعَلَّهُمْ يَرْشُدُونَ"
                  "\nМөн [Мухаммед], Миний үйлчлэгчид чамаас Миний талаар асуухад - би үнэхээр ойрхон байна. Тэр намайг дуудах үед би гуйгчийн дуудлагад хариулдаг. Тиймээс тэд [зөв] чиглүүлэгч болохын тулд Надад [дуулгавартайгаар] хариулж, Надад итгэгтүн.",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                  minFontSize: 14,
                  maxFontSize: 18,
                  overflow: TextOverflow.visible,
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 15),
        GestureDetector(
          onTap: () {
            GoRouter.of(context).push('/dhikr');
          },
          child: SizedBox(
            width: responsiveWidth * 0.90,
            child: ElevatedButton.icon(
              onPressed: () => GoRouter.of(context).push('/dhikr'),
              icon: const Icon(Icons.spa_outlined),
              label: const Text('Dhikr'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 150),
      ],
    );
  }
}
