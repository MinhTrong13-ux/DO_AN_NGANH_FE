import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';

class AuthController extends GetxController {
  final Dio _dio = Dio();
  var isLoading = false.obs;

  Future<void> login (String phone, String password) async {
    try{
      isLoading.value = true;

      _dio.options.headers.remove('Authorization');

      final tokenResponse = await _dio.post(ApiConstants.login,
        data: {
          'username': phone,
          'password': password,
          'grant_type': 'password',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      if (tokenResponse.statusCode == 200){
        final tokenData = tokenResponse.data;
        final accessToken = tokenData['access_token'];
        final refreshToken = tokenData['refresh_token'];

        await _fetchUserProfileAndNavigate(accessToken, refreshToken);
      }
    } on DioException catch(e) {
      if (e.response != null) {
        print('Lỗi từ Server: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Lỗi kết nối/Mạng: ${e.message}');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchUserProfileAndNavigate(String accessToken, String refreshToken) async {
    try{
      _dio.options.headers['Authorization'] = 'Bearer $accessToken';

      final profileResponse = await _dio.get(ApiConstants.baseUrl + '/users/me/');

      if (profileResponse.statusCode == 200){
        final profileData = profileResponse.data;
        final String role = profileData['role'] ?? 'unknown';
        final int id = profileData['id'];

        if (role =='unknown') {
          Get.snackbar('Lỗi', 'Không thể xác định vai trò của người dùng.',
              snackPosition: SnackPosition.BOTTOM);
          return;
        }
        await LocalStorage.saveAuthData(accessToken, refreshToken, role, id);

        _navigateByRole(role);
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Lỗi lấy Profile (Server): ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Lỗi lấy Profile (Mạng): ${e.message}');
      }
      Get.snackbar('Lỗi', 'Không thể lấy thông tin tài khoản', snackPosition: SnackPosition.BOTTOM);
    } catch (e){
      print('Lỗi nội bộ: $e');
      Get.snackbar('Lỗi', 'Không thể lấy thông tin tài khoản', snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _navigateByRole(String role) {
    if(role == 'farmer') {
      Get.offAllNamed(AppRoutes.farmerHome);
    } else if (role == 'company') {
      Get.offAllNamed(AppRoutes.companyHome);
    } else if (role == 'store') {
      Get.offAllNamed(AppRoutes.storeHome);
    }
  }

  void logout() async {
    await LocalStorage.clearAuthData();
    _dio.options.headers.remove('Authorization');
    Get.offAllNamed(AppRoutes.login);
  }
}