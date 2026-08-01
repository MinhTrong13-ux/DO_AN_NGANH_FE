import 'package:shared_preferences/shared_preferences.dart';
//Future trong Dart là một lớp đại diện cho các tác vụ bất đồng bộ (asynchronous), mang lại một giá trị hoặc lỗi sẽ xuất hiện ở tương lai. Nó có hai trạng thái chính là chưa hoàn thành (uncompleted) và đã hoàn thành (completed)
class LocalStorage {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveAuthData(String accessToken, String refreshToken, String role,int id) async {
    await _prefs.setString('access_token', accessToken);
    await _prefs.setString('refresh_token', refreshToken);
    await _prefs.setString('role', role);
    await _prefs.setInt('user_id', id);
  }

  static String? getAccessToken() => _prefs.getString('access_token');
  static String? getRefreshToken() => _prefs.getString('refresh_token');
  static String? getRole() => _prefs.getString('role');
  static int? getUserId() => _prefs.getInt('user_id');

  static Future<void> clearAuthData() async {
    await _prefs.remove('access_token');
    await _prefs.remove('refresh_token');
    await _prefs.remove('role');
    await _prefs.remove('user_id');
  }
}
