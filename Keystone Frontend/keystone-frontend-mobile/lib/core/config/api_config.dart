import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    if (!(!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux))) {
      if (Platform.isAndroid) {
        return dotenv.get('DEV_BASE_URL_EMULATOR',
            fallback: 'http://10.0.2.2:8080/api');
      } else {
        return dotenv.get('DEV_BASE_URL_DEVICE',
            fallback: 'http://192.168.1.100:8080/api');
      }
    } else {
      return dotenv.get('BASE_URL',
          fallback: 'https://api.keystone.com/api');
    }
  }

  static String get apiKey => dotenv.get('API_KEY');

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
}