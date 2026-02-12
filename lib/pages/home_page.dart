import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:io' show Platform;
import '../utils/prayerTimeCard.dart';
import '../database.dart';
// Theme is derived from context; no Hive for theme toggling
import 'package:hive_ce/hive.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'home_content.dart';
import 'dart:async';
import '../utils/countDown.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DataBase db = DataBase();
  bool isLoading = true;
  bool hasError = false;
  String? errorMessage;
  int retryCount = 0;
  Timer? _retryTimer;
  static const int maxRetries = 3;

  final _box = Hive.box('mybox'); // keep for data, not theme
  String? selectedCity;
  String? selectedMethod;
  String? date;
  int img = 0;
  
  StreamSubscription<BoxEvent>? _methodSubscription;
  StreamSubscription<BoxEvent>? _prayerTimesSubscription;

  @override
  void initState() {
    super.initState();
    _setupSubscriptions();
    _loadData();
  }
// 

  void _setupSubscriptions() {
    _methodSubscription = _box.watch(key: 'selectedMethod').listen((BoxEvent event) {
      final dynamic rawValue = event.value;
      if (rawValue == null) {
        return;
      }
      final String methodId = rawValue.toString();
      if (!mounted || selectedMethod == methodId) {
        return;
      }
      setState(() {
        selectedMethod = methodId;
        isLoading = true;
      });
      unawaited(_refreshPrayerTimes());
    });

    _prayerTimesSubscription = _box.watch(key: 'PRAYER_TIMES').listen((BoxEvent event) {
      final dynamic rawValue = event.value;
      if (!mounted || rawValue == null) {
        return;
      }
      if (rawValue is List) {
        final List<String> updatedTimes = rawValue.map((dynamic time) => time.toString()).toList();
        setState(() {
          db.prayerTimes = updatedTimes;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> _refreshPrayerTimes() async {
    setState(() {
      isLoading = true;
      hasError = false;
      errorMessage = null;
    });

    final result = await db.fetchData();
    
    if (!mounted) {
      return;
    }

    if (result.isSuccess) {
      setState(() {
        isLoading = false;
        hasError = false;
        errorMessage = null;
        retryCount = 0;
      });
    } else {
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = _getErrorMessage(result.status);
      });
      
      // Auto-retry logic
      if (retryCount < maxRetries) {
        retryCount++;
        final delaySeconds = retryCount * 2; // Exponential backoff: 2s, 4s, 6s
        _retryTimer?.cancel();
        _retryTimer = Timer(Duration(seconds: delaySeconds), () {
          if (mounted) {
            _refreshPrayerTimes();
          }
        });
      }
    }
  }

  String _getErrorMessage(FetchStatus status) {
    switch (status) {
      case FetchStatus.noInternet:
        return 'Интернэт холболт алга';
      case FetchStatus.timeout:
        return 'Хүсэлт хугацаа хэтэрсэн';
      case FetchStatus.serverError:
        return 'Серверийн алдаа';
      default:
        return 'Алдаа гарлаа';
    }
  }

  @override
  void dispose() {
    _methodSubscription?.cancel();
    _prayerTimesSubscription?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      hasError = false;
      errorMessage = null;
    });

    final result = await db.firstInit();
    selectedCity = _box.get('selectedCity'); // may return null at first
    selectedMethod = _box.get('selectedMethod'); // may return null at first
    date = _box.get('date');
    img = _box.get('img');
    
    if (result.isSuccess) {
      setState(() {
        isLoading = false;
        hasError = false;
        errorMessage = null;
      });
    } else {
      // Handle error from first init (e.g., no internet on first launch)
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage = _getErrorMessage(result.status);
      });
      
      // Auto-retry logic for first launch failures
      if (retryCount < maxRetries) {
        retryCount++;
        final delaySeconds = retryCount * 2; // Exponential backoff: 2s, 4s, 6s
        _retryTimer?.cancel();
        _retryTimer = Timer(Duration(seconds: delaySeconds), () {
          if (mounted) {
            _loadData();
          }
        });
      }
    }
  }

  // @override
  // void dispose() {
  //   db.firstInit();
  //   super.dispose();
  // }

  void _showDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
              final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Хотоо сонгоно уу",
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 22,
              color: colorScheme.onSurface,
            ),
          ),
          content: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  db.options.map((String value) {
                    return Container(
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 0,
                          horizontal: 0,
                        ),
                        elevation: 0,

                        child: ListTile(
                          title: Text(
                            value,
                            style: TextStyle(
                              fontWeight:
                                  (selectedCity == null &&
                                              value == 'Улаанбаатар') ||
                                          selectedCity == value
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                              color: colorScheme.onSurface,
                            ),
                          ),

                          tileColor:
                              selectedCity == value
                                  ? colorScheme.surfaceContainerLowest
                                  : colorScheme.surfaceContainerLow,
                          onTap: () async {
                            Navigator.of(context).pop();
                            await _box.put('selectedCity', value);
                            await db.fetchData();
                            setState(() {
                              selectedCity = value;
                              db.prayerTimes; // Update the state
                            });
                          },
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Цуцлах"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
      final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
    // final screenHeight = MediaQuery.of(context).size.height;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    var screenWidth = MediaQuery.of(context).size.width;
    var responsiveWidth = screenWidth;
    if (screenWidth > 450 && !isPortrait) {
      responsiveWidth = responsiveWidth * 0.7;
    }
    if (screenWidth > 750 && !isPortrait) {
      responsiveWidth = responsiveWidth * 0.5;
    }
    final prayerLabels = ['Фажр', 'Зухр', 'Аср', 'Магриб', 'Ишаа', 'Sunrise'];
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: [
                Column(
                  children: [
                    Container(
                      height: 130 + responsiveWidth * 0.25,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        image: DecorationImage(
                          image: AssetImage(
                            "assets/images/img$img.jpg",
                          ), // 📁 Make sure it's added to pubspec.yaml
                          fit: BoxFit.cover, // or BoxFit.fill, contain, etc.
                        ),
                      ),
                      width: screenWidth,
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(1),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    SizedBox(height: 15),
                    Container(
                      padding: EdgeInsets.all(15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Islam.mn',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: IconButton(
                                      icon: const Icon(Icons.location_on),
                                      padding: EdgeInsets.all(0),
                                      color: Colors.white,
                                      onPressed: _showDialog,
                                      constraints: BoxConstraints(maxHeight: 1),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      _showDialog();
                                    },
                                    child: Text(
                                      selectedCity ?? 'Улаанбаатар',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.normal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                  // SizedBox(width: 4),
                                ],
                              ),
                              AutoSizeText(
                                date ?? 'Loading',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.normal,
                                ),
                                minFontSize: 6,
                                maxFontSize: 16,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    isLoading
                        ? SizedBox(
                          height: responsiveWidth * 0.25,
                          child: Center(
                            child: Platform.isIOS
                                ? const CupertinoActivityIndicator(
                                    color: Colors.white,
                                    radius: 14,
                                  )
                                : const CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                          ),
                        )
                        : hasError
                            ? Container(
                                height: responsiveWidth * 0.25,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        color: Colors.white.withOpacity(0.9),
                                        size: 32,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        errorMessage ?? 'Алдаа гарлаа',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      Platform.isIOS
                                          ? CupertinoButton(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 8,
                                              ),
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(8),
                                              onPressed: () {
                                                retryCount = 0;
                                                _refreshPrayerTimes();
                                              },
                                              child: const Text(
                                                'Дахин оролдох',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          : ElevatedButton.icon(
                                              onPressed: () {
                                                retryCount = 0;
                                                _refreshPrayerTimes();
                                              },
                                              icon: const Icon(
                                                Icons.refresh,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              label: const Text(
                                                'Дахин оролдох',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.white.withOpacity(0.2),
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 20,
                                                  vertical: 10,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              )
                            : db.prayerTimes.isEmpty
                                ? SizedBox(
                                    height: responsiveWidth * 0.25,
                                    child: Center(
                                      child: Text(
                                        'Мэдээлэл байхгүй',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(prayerLabels.length - 1, (
                                        index,
                                      ) {
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            SizedBox(width: responsiveWidth * 0.01),
                                            if (index == 0)
                                              SizedBox(width: responsiveWidth * 0.01),
                                            prayerTimeCard(
                                              label: prayerLabels[index],
                                              date: db.prayerTimes[index],
                                              width: responsiveWidth,
                                            ),
                                            SizedBox(width: responsiveWidth * 0.01),
                                            if (index == prayerLabels.length - 2)
                                              SizedBox(width: responsiveWidth * 0.01),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                    Container(
                      padding: EdgeInsets.all(15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(100),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  padding: EdgeInsets.only(
                                    left: 6,
                                    right: 6,
                                    top: 2,
                                    bottom: 2,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.wb_sunny_outlined,
                                        color: Colors.yellow,
                                        size: responsiveWidth * 0.04,
                                      ),
                                      SizedBox(width: 4),
                                      AutoSizeText(
                                        isLoading || db.prayerTimes.isEmpty
                                            ? 'Loading'
                                            : 'Нар: ' + db.prayerTimes[5],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: responsiveWidth * 0.03,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        minFontSize: 12,
                                        maxFontSize: 24,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          isLoading || db.prayerTimes.isEmpty
                              ? AutoSizeText(
                                'Loading',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: responsiveWidth * 0.03,
                                  fontWeight: FontWeight.normal,
                                ),
                                minFontSize: 12,
                                maxFontSize: 24,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                              : CountDown(
                                prayerTimes: db.prayerTimes.cast<String>(),
                                width: responsiveWidth,
                              ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ],
            ),
            SingleChildScrollView(child: HomeContent()),
          ],
        ),
      ),
    );
  }
}
