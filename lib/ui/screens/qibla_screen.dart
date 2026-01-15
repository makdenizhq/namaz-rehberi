import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import '../../logic/services/qibla_service.dart';
import '../../core/theme/app_colors.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? qiblaDirection;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initQibla();
  }

  Future<void> _initQibla() async {
    try {
      Position position = await QiblaService.getCurrentLocation();
      setState(() {
        qiblaDirection = QiblaService.calculateQiblaDirection(
          position.latitude,
          position.longitude,
        );
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('KIBLE PUSULASI'),
        backgroundColor: Colors.transparent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : errorMessage != null
              ? Center(child: Text(errorMessage!, style: const TextStyle(color: Colors.white)))
              : _buildCompass(),
    );
  }

  Widget _buildCompass() {
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primaryGold));
        }

        double? direction = snapshot.data!.heading;
        if (direction == null) {
          return const Center(child: Text('Cihaz pusulayı desteklemiyor.'));
        }

        // Calculate rotation: (Heading - QiblaDirection)
        // We want the arrow to point to Qibla relative to the device's North
        double qiblaAngle = qiblaDirection!;
        double diff = (qiblaAngle - direction);
        
        // Haptic feedback when aligned
        if ((diff.abs() < 2 || (360 - diff.abs()) < 2)) {
          HapticFeedback.selectionClick();
        }

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.darkGreen, AppColors.background],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Kıble Açısı: ${qiblaAngle.toStringAsFixed(1)}°',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 48),
              Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Circle
                  Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryGold.withOpacity(0.2), width: 8),
                    ),
                  ),
                  // Compass Plate (Rotates with device heading)
                  Transform.rotate(
                    angle: (direction * (math.pi / 180) * -1),
                    child: Opacity(
                      opacity: 0.5,
                      child: Image.asset(
                        'assets/images/compass_plate.png', // Placeholder for now
                        width: 250,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.explore_outlined,
                          size: 250,
                          color: AppColors.primaryGold.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ),
                  // Qibla Arrow (Points to Kaaba)
                  Transform.rotate(
                    angle: (diff * (math.pi / 180)),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.keyboard_arrow_up,
                          size: 100,
                          color: AppColors.primaryGold,
                        ),
                        SizedBox(height: 100),
                      ],
                    ),
                  ),
                  // Center Mosque Icon
                  const Icon(
                    Icons.mosque,
                    size: 50,
                    color: AppColors.primaryGold,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              const Text(
                'Oku yeşil alana getirin',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        );
      },
    );
  }
}
