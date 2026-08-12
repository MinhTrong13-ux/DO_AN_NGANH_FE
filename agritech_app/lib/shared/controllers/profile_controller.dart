import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../core/storage/local_storage.dart';
import '../../core/constants/api_constants.dart';
import '../../core/routes/app_routes.dart';
import 'package:flutter/material.dart';

class ProfileController extends GetxController {
  var currentRole = 'farmer'.obs;
  var userData = <String, dynamic>{}.obs;
  var firstName = 'Người dùng'.obs;
  var lastName = ''.obs;
  var userAvatarUrl = ''.obs;
  var province = ''.obs;
  var commune = ''.obs;
  var phoneNo = ''.obs;
  var addressDetail = ''.obs;
  var email = ''.obs;
  int? userId;
  var taxCode = ''.obs;
  var description = ''.obs;
  var isVerified = false.obs;
  var bankId = ''.obs;
  var bankAccountNo = ''.obs;
  var bankAccountName = ''.obs;
  var isLoadingProfile = false.obs;
  var isChangingPassword = false.obs;

  String get fullName {
    if (lastName.value.isEmpty) return firstName.value;
    return '${lastName.value} ${firstName.value}'.trim();
  }

  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _initUserData();
  }

  void _setupDioHeader() {
    final token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> _initUserData() async {
    _setupDioHeader();
    currentRole.value = (LocalStorage.getRole() ?? 'farmer').toLowerCase();
    userId = LocalStorage.getUserId();

    if (userId != null) {
      fetchUserProfile();
    } else {
      print('Cảnh báo: Không tìm thấy userId trong LocalStorage!');
    }
  }


  String _getProfileApiUrl(int id) {
    if (currentRole.value == 'company') {
      return ApiConstants.getCompanyProfile(id);
    } else if (currentRole.value == 'store') {
      return ApiConstants.getStoreProfile(id);
    }
    return ApiConstants.getFarmerProfile(id);
  }

  Future<void> fetchUserProfile() async {
    if (userId == null) return;

    isLoadingProfile.value = true;
    try {
      _setupDioHeader();

      final String apiUrl = _getProfileApiUrl(userId!);
      final response = await dio.get(apiUrl);

      if (response.statusCode == 200) {
        final data = response.data;

        userData.value = data;
        firstName.value = data['first_name'] ?? 'Người dùng';
        lastName.value = data['last_name'] ?? '';
        userAvatarUrl.value = data['avatar'] ?? '';
        province.value = data['province__name'] ?? '';
        commune.value = data['commune__name'] ?? '';
        phoneNo.value = data['phone'] ?? '';
        addressDetail.value = data['address_detail'] ?? '';
        email.value = data['email'] ?? '';

        taxCode.value = data['tax_code'] ?? '';
        description.value = data['description'] ?? '';
        isVerified.value = data['is_verified'] ?? false;

        bankId.value = data['bank_id'] ?? '';
        bankAccountNo.value = data['bank_account_no'] ?? '';
        bankAccountName.value = data['bank_account_name'] ?? '';
      }
    } catch (e) {
      print('Lỗi tải thông tin user từ API: $e');
    } finally {
      isLoadingProfile.value = false;
    }
  }

  void updateProfile() async {
    await Get.toNamed(AppRoutes.updateProfile);
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    isChangingPassword.value = true;
    _setupDioHeader();
    try {
      final response = await dio.post(
        ApiConstants.changePassword,
        data: {'old_password': oldPassword, 'new_password': newPassword},
      );
      if (response.statusCode == 200) {
        if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
          Get.back();
        }
      }
      Get.snackbar(
        'Thành công',
        'Đổi mật khẩu thành công. Vui lòng đăng nhập lại!',
        backgroundColor: Colors.green[600],
        colorText: Colors.white,
      );
      LocalStorage.clearAuthData();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      print("Lỗi đổi mật khẩu: $e");

      String errorMessage = 'Không thể đổi mật khẩu. Vui lòng thử lại.';

      if (e is DioException && e.response?.data != null) {
        errorMessage =
        'Mật khẩu hiện tại không chính xác hoặc dữ liệu không hợp lệ.';
      }

      Get.snackbar(
        'Thất bại',
        errorMessage,
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isChangingPassword.value = false;
    }
  }
}