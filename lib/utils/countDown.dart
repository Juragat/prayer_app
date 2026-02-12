import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:auto_size_text/auto_size_text.dart';

class CountDown extends StatefulWidget {
  final List<String> prayerTimes; // Ex: ['04:00', '12:30', ...]
  final double width;
  const CountDown({super.key, required this.prayerTimes, required this.width});

  @override
  State<CountDown> createState() => _CountDownState();
}

class _CountDownState extends State<CountDown> {
  Timer? _timer;
  Duration remaining = Duration.zero;
  String nextPrayerLabel = "";
  int nextPrayerIndex = 0;
  late final double width;
  @override
  void initState() {
    super.initState();
    _updateCountdown(); // Find initial countdown target
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant CountDown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.prayerTimes != oldWidget.prayerTimes) {
      _updateCountdown();
    }
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);

    for (int i = 0; i < widget.prayerTimes.length; i++) {
      final timeStr = widget.prayerTimes[i];
      final dateTime = DateTime.parse('$today $timeStr:00');
      if (now.isBefore(dateTime)) {
        setState(() {
          remaining = dateTime.difference(now);
          nextPrayerIndex = i;
          nextPrayerLabel = _getPrayerLabel(i);
        });
        return;
      }
    }

    // If all today's prayers are passed, countdown to tomorrow's first prayer
    final tomorrow = now.add(Duration(days: 1));
    final firstPrayerTime = DateTime.parse(
      '${DateFormat('yyyy-MM-dd').format(tomorrow)} ${widget.prayerTimes[0]}:00',
    );
    setState(() {
      remaining = firstPrayerTime.difference(now);
      nextPrayerIndex = 0;
      nextPrayerLabel = _getPrayerLabel(0);
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (remaining.inSeconds <= 1) {
        _updateCountdown(); // Move to next prayer when time hits
      } else {
        setState(() {
          remaining = remaining - Duration(seconds: 1);
        });
      }
    });
  }

  String _getPrayerLabel(int index) {
    const labels = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha', 'Sunrise'];
    return labels[index % labels.length];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(100),
          borderRadius: BorderRadius.circular(100),
        ),
        padding: EdgeInsets.only(left: 6, right: 6, top: 2, bottom: 2),
        child: Row(
          children: [
            Icon(Icons.timer_outlined, color: Colors.lightBlue, size: widget.width * 0.04),
            SizedBox(width: 4),
            AutoSizeText(
              'Дараагийн ${formatDuration(remaining)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.width * 0.03,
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
    );
  }
}
