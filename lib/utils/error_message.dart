import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../services/api_client.dart';

const String defaultErrorMessage = 'Terjadi kesalahan. Silakan coba lagi.';

String errorMessageOf(Object error, {String fallback = defaultErrorMessage}) {
  if (error is ApiException) {
    return error.message.trim().isEmpty ? fallback : error.message;
  }
  if (error is TimeoutException) return NetworkException.timeoutMessage;
  if (error is SocketException || error is http.ClientException) {
    return NetworkException.offlineMessage;
  }
  if (error is Error || error is FormatException) return fallback;

  final text = error
      .toString()
      .replaceFirst(RegExp(r'^Exception:\s*'), '')
      .trim();
  if (text.contains('SocketException') || text.contains('ClientException')) {
    return NetworkException.offlineMessage;
  }
  if (text.contains('TimeoutException')) return NetworkException.timeoutMessage;
  return text.isEmpty ? fallback : text;
}
