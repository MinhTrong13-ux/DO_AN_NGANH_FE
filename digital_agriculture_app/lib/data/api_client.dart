import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio dio;
  final storage = const FlutterSecureStorage();

  // 10.0.2.2 là địa chỉ localhost của máy tính khi nhìn từ máy ảo Android
  // Nếu chạy trên máy ảo iOS (Simulator), đổi thành 127.0.0.1
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1/';

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Thêm Interceptor để tự động gắn Token và bắt lỗi
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Lấy token từ bộ nhớ an toàn (Secure Storage)
          final token = await storage.read(key: 'access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Bắt lỗi 401 Unauthorized (Token hết hạn hoặc sai)
          if (e.response?.statusCode == 401) {
            // TODO: Xử lý logic xóa token cũ và điều hướng về trang Login
            await storage.delete(key: 'access_token');
            // Gợi ý: Có thể sử dụng GoRouter để push về '/login' ở đây
          }
          return handler.next(e);
        },
      ),
    );
  }
}