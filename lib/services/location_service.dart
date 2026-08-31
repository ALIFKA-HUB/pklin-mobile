import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Get the current device GPS position.
  /// Handles permission requests and service availability checks.
  /// Returns a Position object or throws an exception with a user-friendly message.
  Future<Position> getCurrentPosition() async {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException('GPS tidak aktif. Silakan aktifkan GPS di pengaturan perangkat Anda.');
    }

    // Check and request permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationException('Izin lokasi ditolak. Aplikasi membutuhkan akses lokasi untuk presensi.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
        'Izin lokasi ditolak secara permanen. Silakan buka Pengaturan > Aplikasi > PKLin > Izin > Lokasi untuk mengaktifkannya.',
      );
    }

    // Get position with high accuracy
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    // Anti-Fraud: Detect Mock / Fake GPS location
    if (position.isMocked) {
      throw LocationException(
        'Terdeteksi penggunaan lokasi tiruan (Fake GPS/Mock Location). Harap matikan aplikasi pemalsu lokasi untuk melakukan presensi.',
      );
    }

    return position;
  }

  /// Calculate distance in meters between two GPS coordinates using Geolocator's built-in Haversine.
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}

/// Custom exception for location errors with user-friendly messages.
class LocationException implements Exception {
  final String message;
  LocationException(this.message);

  @override
  String toString() => message;
}
