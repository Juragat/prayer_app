import 'package:hive_ce/hive.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:async';

enum FetchStatus { success, noInternet, timeout, serverError, unknown }

class FetchResult {
  final FetchStatus status;
  final String? errorMessage;
  
  FetchResult(this.status, {this.errorMessage});
  
  bool get isSuccess => status == FetchStatus.success;
  bool get hasError => status != FetchStatus.success;
}

class DataBase {
  List prayerTimes = [];

  List<String> options = [
    'Улаанбаатар',
    'Архангай',
    'Баян-Өлгий',
    'Баянхонгор',
    'Булган',
    'Дархан-Уул',
    'Дорнод',
    'Дорноговь',
    'Дундговь',
    'Говь-Алтай',
    'Говьсүмбэр',
    'Хэнтий',
    'Ховд',
    'Хөвсгөл',
    'Орхон',
    'Өмнөговь',
    'Өвөрхангай',
    'Сэлэнгэ',
    'Сүхбаатар',
    'Төв',
    'Увс',
    'Завхан',
  ];

  Map<String, String> cityMap = {
    'Улаанбаатар': 'Ulaanbaatar',
    'Архангай': 'Arkhangai',
    'Баян-Өлгий': 'Bayan-Ölgii',
    'Баянхонгор': 'Bayankhongor',
    'Булган': 'Bulgan',
    'Дархан-Уул': 'Darkhan-Uul',
    'Дорнод': 'Dornod',
    'Дорноговь': 'Dornogovi',
    'Дундговь': 'Dundgovi',
    'Говь-Алтай': 'Govi-Altai',
    'Говьсүмбэр': 'Govisümber',
    'Хэнтий': 'Khentii',
    'Ховд': 'Khovd',
    'Хөвсгөл': 'Khövsgöl',
    'Орхон': 'Orkhon',
    'Өмнөговь': 'Ömnögovi',
    'Өвөрхангай': 'Övörkhangai',
    'Сэлэнгэ': 'Selenge',
    'Сүхбаатар': 'Sükhbaatar',
    'Төв': 'Töv',
    'Увс': 'Uvs',
    'Завхан': 'Zavkhan',
  };

  final _box = Hive.box('mybox');

  Future<FetchResult> firstInit() async {
    final date1 = _box.get('date');
    var img = _box.get('img') ?? -1;
    DateTime now = DateTime.now();
    String date2 = DateFormat('y-MM-dd').format(now);

    if (img >= 4) {
      img = 0;
    } else {
      img++;
    }
    
    await _box.put('img', img);
    
    // Check if we need to fetch new data (new day or first time)
    if (date1 != date2 || date1 == null) {
      // Need fresh data - fetch from server
      final result = await fetchData();
      
      // Only update date if fetch was successful
      if (result.isSuccess) {
        await _box.put('date', date2);
      }
      
      return result;
    } else {
      // Same day - use cached data
      prayerTimes = _box.get('PRAYER_TIMES') ?? [];
      return FetchResult(FetchStatus.success);
    }
  }

  Future<FetchResult> fetchData() async {
    // Get Cyrillic name from box
    final cyrillicCity = _box.get('selectedCity') ?? 'Улаанбаатар';
    final method = _box.get('selectedMethod') ?? '3';

    // Convert to Latin
    final latinCity = cityMap[cyrillicCity] ?? 'Ulaanbaatar';

    final url = Uri.parse(
      'https://api.aladhan.com/v1/timingsByCity?city=$latinCity&country=Mongolia&method=$method',
    );

    try {
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final timings = data['data']['timings'];

        prayerTimes = [
          timings['Fajr'],
          timings['Dhuhr'],
          timings['Asr'],
          timings['Maghrib'],
          timings['Isha'],
          timings['Sunrise'],
        ];

        await _box.put('PRAYER_TIMES', prayerTimes);
        return FetchResult(FetchStatus.success);
      } else {
        // Load cached data if available
        final cached = _box.get('PRAYER_TIMES');
        if (cached != null) {
          prayerTimes = cached;
        }
        return FetchResult(
          FetchStatus.serverError,
          errorMessage: 'Server returned ${response.statusCode}',
        );
      }
    } on SocketException catch (_) {
      // Load cached data if available
      final cached = _box.get('PRAYER_TIMES');
      if (cached != null) {
        prayerTimes = cached;
      }
      return FetchResult(
        FetchStatus.noInternet,
        errorMessage: 'No internet connection',
      );
    } on TimeoutException catch (_) {
      // Load cached data if available
      final cached = _box.get('PRAYER_TIMES');
      if (cached != null) {
        prayerTimes = cached;
      }
      return FetchResult(
        FetchStatus.timeout,
        errorMessage: 'Request timed out',
      );
    } catch (e) {
      // Load cached data if available
      final cached = _box.get('PRAYER_TIMES');
      if (cached != null) {
        prayerTimes = cached;
      }
      return FetchResult(
        FetchStatus.unknown,
        errorMessage: 'Unknown error: $e',
      );
    }
  }
}
