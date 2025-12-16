import 'dart:io';

class ResidentConfig {
  
  static String get baseUrl {
    if (Platform.isAndroid) return 'http://10.0.2.2:8001';
    return 'http://127.0.0.1:8001';
  }
  static const String pusherKey = '';
  static const String pusherCluster = 'mt1';
  static const bool pusherEnabled = false;
}
