import 'package:flutter/material.dart';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'package:permission_handler/permission_handler.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  _QiblaScreenState createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> with SingleTickerProviderStateMixin {
  double? _qiblaDirection;
  double? _heading;
  late AnimationController _animationController;
  late Animation<double> _animation;
  double _currentAngle = 0;
  double _targetAngle = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _setupPermissions();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _smoothRotate(double newAngle) {
    double diff = (newAngle - _currentAngle + 360) % 360;
    if (diff > 180) {
      diff -= 360;
    }

    _targetAngle = _currentAngle + diff;

    _animation = Tween<double>(
      begin: _currentAngle,
      end: _targetAngle,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animationController.forward(from: 0);
    _currentAngle = _targetAngle;
  }

  Future<void> _setupPermissions() async {
    await Permission.locationWhenInUse.request();
    await Permission.sensors.request();
    _initLocationAndCompass();
  }

  Future<void> _initLocationAndCompass() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.always &&
            permission != LocationPermission.whileInUse) {
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      double bearing = _calculateQiblaDirection(
        position.latitude,
        position.longitude,
      );
      setState(() {
        _qiblaDirection = bearing;
      });

      FlutterCompass.events?.listen((event) {
        if (event.heading != null && _qiblaDirection != null) {
          setState(() {
            _heading = event.heading;
            double angle = ((_qiblaDirection! - _heading!) + 360) % 360;
            _smoothRotate(angle);
          });
        }
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  double _calculateQiblaDirection(double userLat, double userLon) {
    const double kaabaLat = 21.4225;
    const double kaabaLon = 39.8262;

    double lat1 = vm.radians(userLat);
    double lat2 = vm.radians(kaabaLat);
    double dLon = vm.radians(kaabaLon - userLon);

    double y = sin(dLon) * cos(lat2);
    double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
    double bearing = atan2(y, x);
    return (vm.degrees(bearing) + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAligned = _heading != null && 
                      _qiblaDirection != null && 
                      ((_qiblaDirection! - _heading!).abs() % 360 < 5 || 
                       (_qiblaDirection! - _heading!).abs() % 360 > 355);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text("Qibla Finder",style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.onSecondary,
        foregroundColor: colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Compass Card
                Card(
                  elevation: 8,
                  shadowColor: colorScheme.shadow.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Container(
                    width: 320,
                    height: 320,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: colorScheme.onSecondary,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Compass circle background
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primaryContainer,
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.shadow.withOpacity(0.15),
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        // Direction markers
                        ...List.generate(12, (index) {
                          return Transform.rotate(
                            angle: (index * 30) * pi / 180,
                            child: Container(
                              width: 240,
                              height: 240,
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 2,
                                height: index % 3 == 0 ? 16 : 10,
                                decoration: BoxDecoration(
                                  color: index % 3 == 0 
                                      ? colorScheme.primary.withOpacity(0.6)
                                      : colorScheme.outline.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                            ),
                          );
                        }),
                        // Animated compass needle
                        AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: vm.radians(_animation.value),
                              child: Icon(
                                Icons.navigation_rounded,
                                size: 120,
                                color: isAligned 
                                    ? colorScheme.primary
                                    : colorScheme.onSurface,
                                shadows: [
                                  Shadow(
                                    color: colorScheme.shadow.withOpacity(0.3),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        // Center dot
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.onSurface,
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                
                // Status indicator
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: isAligned 
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAligned ? Icons.check_circle : Icons.explore,
                        color: isAligned 
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isAligned ? "Aligned with Qibla" : "Finding Direction...",
                        style: TextStyle(
                          color: isAligned 
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Info cards
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildInfoCard(
                      context,
                      'Qibla',
                      _qiblaDirection?.toStringAsFixed(1) ?? '---',
                      Icons.mosque_outlined,
                    ),
                    _buildInfoCard(
                      context,
                      'Heading',
                      _heading?.toStringAsFixed(1) ?? '---',
                      Icons.explore_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String value, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
              color: colorScheme.onSecondary,

      child: Container(
        width: 140,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: colorScheme.primary,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$value°',
              style: TextStyle(
                fontSize: 20,
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}