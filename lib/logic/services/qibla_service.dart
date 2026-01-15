import 'dart:math';
import 'package:geolocator/geolocator.dart';

class QiblaService {
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  /// Calculates the bearing from current location to Kaaba
  static double calculateQiblaDirection(double currentLat, double currentLng) {
    double lat1 = currentLat * pi / 180.0;
    double lng1 = currentLng * pi / 180.0;
    double lat2 = kaabaLat * pi / 180.0;
    double lng2 = kaabaLng * pi / 180.0;

    double dLng = lng2 - lng1;

    double y = sin(dLng) * cos(lat2);
    double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    
    double bearing = atan2(y, x);
    bearing = bearing * 180.0 / pi;
    bearing = (bearing + 360) % 360;

    return bearing;
  }

  /// Gets current position of the device
  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Konum servisleri kapalı.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Konum izinleri reddedildi.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Konum izinleri kalıcı olarak reddedildi.');
    }

    return await Geolocator.getCurrentPosition();
  }
}
