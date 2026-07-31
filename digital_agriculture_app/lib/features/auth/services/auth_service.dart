// Đường dẫn: lib/features/auth/services/auth_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../data/api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final storage = const FlutterSecureStorage();

  Future<bool> login(String phone, String password) async {
    try {
      // Gọi API đăng nhập. (Nhớ đổi 'auth/login/' cho khớp với URL urls.py của bạn)
      final response = await _apiClient.dio.post(
        'login/', // Ví dụ URL login của bạn
        data: {
          'phone': phone,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Giả sử API Django SimpleJWT trả về { "access": "...", "refresh": "..." }
        final accessToken = response.data['access'];
        final refreshToken = response.data['refresh'];

        // Lưu Token an toàn vào thiết bị
        await storage.write(key: 'access_token', value: accessToken);
        await storage.write(key: 'refresh_token', value: refreshToken);

        return true;
      }
      return false;
    } on DioException catch (e) {
      // Bắt lỗi từ Django (ví dụ: Sai mật khẩu)
      final errorMessage = e.response?.data['detail'] ?? 'Đăng nhập thất bại. Vui lòng thử lại!';
      throw Exception(errorMessage);
    }
  }
}