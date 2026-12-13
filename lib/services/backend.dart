import 'api_client.dart';
import 'api_config.dart';
import 'auth_service.dart';

class Backend {
  Backend._();

  static final ApiClient client = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    getToken: token,
  );

  static Future<String?> token() async {
    try {
      return await AuthService.getToken();
    } catch (_) {
      return null;
    }
  }

  static Future<bool> isOnline() async {
    final t = await token();
    return t != null && t.isNotEmpty;
  }

  static List<Map<String, dynamic>> list(dynamic body) {
    final data = ApiClient.unwrap(body);
    if (data is! List) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Map<String, dynamic> map(dynamic body) {
    final data = ApiClient.unwrap(body);
    return data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
  }

  static int toInt(dynamic v, [int fallback = 0]) =>
      v is int ? v : int.tryParse('${v ?? ''}') ?? fallback;

  static DateTime toLocalTime(dynamic v) =>
      (DateTime.tryParse('${v ?? ''}') ?? DateTime.now()).toLocal();
}
