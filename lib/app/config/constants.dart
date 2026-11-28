import 'package:flutter/foundation.dart';

class AppConstants {
  // Jika dijalankan di Web/Desktop pakai localhost, jika Emulator Android pakai 10.0.2.2
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    return 'http://10.0.2.2:3000/api';
  }
}
