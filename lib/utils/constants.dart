import 'package:flutter/material.dart';

class AppConstants {
  // Base API URL
  // Use http://10.0.2.2:8000/api for Android Emulator pointing to localhost
  static const String baseUrl = 'http://192.168.0.177:8000/api';

  // Aesthetic Color System (Ink Navy & Slate Pastel Theme)
  static const Color inkNavy = Color(0xFF0F172A);      // Slate 900 (Primary/Header)
  static const Color graphite = Color(0xFF334155);      // Slate 700 (Secondary Text)
  static const Color paperMist = Color(0xFFF8FAFC);      // Slate 50 (Background / Card Base)
  static const Color signalAmber = Color(0xFFD97706);    // Amber 600 (Warning / Pending Status)
  static const Color verifiedTeal = Color(0xFF0D9488);   // Teal 600 (Success / Approved Status)
  static const Color rejectRust = Color(0xFFDC2626);     // Red 600 (Danger / Rejected Status)

  static const Color white = Colors.white;
  static const Color borderGray = Color(0xFFE2E8F0);     // Slate 200
  static const Color unassignedGray = Color(0xFF94A3B8); // Slate 400
}
