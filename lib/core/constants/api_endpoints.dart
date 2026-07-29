import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiEndpoints {
  // Set to true if you want to switch back to local development
  static const bool _useLocal = false;

  static String get baseUrl {
    if (_useLocal) {
      if (kIsWeb) {
        return 'http://localhost:5000/api';
      }
      try {
        if (Platform.isAndroid) {
          // Points to host machine from Android emulator
          return 'http://10.0.2.2:5000/api';
        }
      } catch (_) {}
      return 'http://localhost:5000/api';
    }
    
    return 'https://tanseeq-back-end.vercel.app/api';
  }
}
