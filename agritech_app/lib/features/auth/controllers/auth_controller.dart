import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';

class AuthController extends GetxController {
  final Dio _dio = Dio();
  var isLoading = false.obs;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(String phone, String password) async {
    try {
      isLoading.value = true;

      _dio.options.headers.remove('Authorization');

      final tokenResponse = await _dio.post(
        ApiConstants.login,
        data: {
          'username': phone,
          'password': password,
          'grant_type': 'password',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (tokenResponse.statusCode == 200) {
        final tokenData = tokenResponse.data;
        final accessToken = tokenData['access_token'];
        final refreshToken = tokenData['refresh_token'];

        await _fetchUserProfileAndNavigate(accessToken, refreshToken);
        Get.snackbar(
          'Thành công',
          'Đăng nhập thành công!',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
        );
      }
    } catch (e) {
      String errorMessage = 'Có lỗi xảy ra, vui lòng thử lại.';

      if (e is DioException) {
        if (e.response?.statusCode == 400 || e.response?.statusCode == 401) {
          errorMessage = 'Số điện thoại hoặc mật khẩu không chính xác!';
        } else {
          errorMessage = 'Lỗi kết nối đến máy chủ.';
        }
      }

      Get.snackbar(
        'Đăng nhập thất bại',
        errorMessage,
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchUserProfileAndNavigate(
      String accessToken, String refreshToken) async {
    try {
      _dio.options.headers['Authorization'] = 'Bearer $accessToken';

      final baseResponse = await _dio.get(ApiConstants.getUserProfile);

      if (baseResponse.statusCode == 200) {
        final baseData = baseResponse.data;
        final String role =
        (baseData['role'] ?? 'unknown').toString().toLowerCase();
        final int id = baseData['id'];

        if (role == 'unknown') {
          Get.snackbar(
            'Lỗi',
            'Không thể xác định vai trò của người dùng.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        String roleProfileUrl = _getProfileUrlByRole(role, id);

        final detailResponse = await _dio.get(roleProfileUrl);

        if (detailResponse.statusCode == 200) {
          final detailData = detailResponse.data;

          final bool isVerified = detailData['is_verified'] ?? false;
          await LocalStorage.saveAuthData(accessToken, refreshToken, role, id);
          _navigateByRole(role, isVerified);
        }
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print(
            'Lỗi lấy Profile (Server): ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Lỗi lấy Profile (Mạng): ${e.message}');
      }
      Get.snackbar('Lỗi', 'Không thể lấy thông tin tài khoản',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      print('Lỗi nội bộ: $e');
      Get.snackbar('Lỗi', 'Không thể lấy thông tin tài khoản',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  String _getProfileUrlByRole(String role, int userId) {
    switch (role) {
      case 'company':
        return ApiConstants.getCompanyProfile(userId);
      case 'store':
        return ApiConstants.getStoreProfile(userId);
      case 'farmer':
      default:
        return ApiConstants.getFarmerProfile(userId);
    }
  }

  void _navigateByRole(String role, bool isVerified) {
    final String formattedRole = role.toLowerCase();
    if ((formattedRole == 'company' || formattedRole == 'store') && !isVerified) {
      Get.offAllNamed(AppRoutes.profile);
      Get.snackbar(
        'Tài khoản chưa xác thực',
        'Vui lòng cập nhật đầy đủ thông tin để được duyệt tài khoản!',
        backgroundColor: Colors.orange[800],
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      return;
    }
    if (formattedRole == 'farmer') {
      Get.offAllNamed(AppRoutes.main);
    } else if (formattedRole == 'company') {
      Get.offAllNamed(AppRoutes.companyMain);
    } else if (formattedRole == 'store') {
      Get.offAllNamed(AppRoutes.storeMain);
    }
  }

  void logout() async {
    await LocalStorage.clearAuthData();
    _dio.options.headers.remove('Authorization');
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
   phoneController.dispose();
   passwordController.dispose();
    super.onClose();
  }
}