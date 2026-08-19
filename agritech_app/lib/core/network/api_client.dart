import 'package:dio/dio.dart';
import 'package:agritech_app/core/storage/local_storage.dart';

class ApiClient {
  static final Dio _dio = Dio()..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = LocalStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Content-Type'] = 'application/json';
        options.headers['Accept'] = 'application/json';

        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        print("Lỗi API: ${e.response?.statusCode} - ${e.requestOptions.path}");
        return handler.next(e);
      },
    ),
  );
  static Dio get instance => _dio;
}