import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';

class RegisterController extends GetxController{
  var currentStep = 1.obs;
  var selectedRole = 'farmer'.obs;
  var isLoading = false.obs;

  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final addressDetailController = TextEditingController();

  var selectedProvinceId = Rxn<int>();
  var selectedCommuneId = Rxn<int>();
  var provinces = <Map<String, dynamic>>[].obs;
  var communes = <Map<String, dynamic>>[].obs;
  final taxCodeController = TextEditingController();
  final descriptionController = TextEditingController();
  final bankIdController = TextEditingController();
  final bankAccountNoController = TextEditingController();
  final bankAccountNameController = TextEditingController();

  final Dio dio = Dio();
  @override
  void onInit() {
    super.onInit();
    fetchProvinces();
  }

  Future<void> fetchProvinces() async {
    try {
      final response = await dio.get(ApiConstants.getProvinces);
      provinces.value = List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Lỗi lấy Tỉnh: $e');
      Get.snackbar('Lỗi', 'Không thể tải danh sách Tỉnh/Thành phố');
    }
  }

  Future<void> fetchCommunes(int provinceId) async {
    try {
      final response = await dio.get(
        ApiConstants.getCommunes,
        queryParameters: {'province_id': provinceId},
      );
      communes.value = List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Lỗi lấy Xã: $e');
      Get.snackbar('Lỗi', 'Không thể tải danh sách Xã/Phường');
    }
  }

  void onProvinceChanged(int? newProvinceId) {
    if (newProvinceId != null && newProvinceId != selectedProvinceId.value) {
      selectedProvinceId.value = newProvinceId;
      selectedCommuneId.value = null;
      communes.clear();
      fetchCommunes(newProvinceId);
    }
  }

  bool validateStep1() {
    String phone = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (phone.isEmpty) {
      _showError('Vui lòng nhập số điện thoại');
      return false;
    }

    final phoneRegex = RegExp(r'^0[0-9]{9}$');
    if (!phoneRegex.hasMatch(phone)) {
      _showError('Số điện thoại không hợp lệ (Gồm 10 chữ số, bắt đầu bằng 0)');
      return false;
    }

    if (password.isEmpty) {
      _showError('Vui lòng nhập mật khẩu');
      return false;
    }

    if (password.length < 6) {
      _showError('Mật khẩu phải có ít nhất 6 ký tự');
      return false;
    }

    return true;
  }

  void nextStep() {
    if (validateStep1()) {
      currentStep.value = 2;
    }
  }
  void _showError(String message) {
    Get.snackbar(
      'Lỗi nhập liệu',
      message,
      backgroundColor: Colors.red[600],
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }
  void previousStep(){
    currentStep.value = 1;
  }
  bool validateStep2() {
    if (lastNameController.text.trim().isEmpty || firstNameController.text.trim().isEmpty) {
      _showError('Vui lòng nhập đầy đủ Họ và Tên đệm/Tên');
      return false;
    }

    if (selectedProvinceId.value == null) {
      _showError('Vui lòng chọn Tỉnh');
      return false;
    }

    if (selectedCommuneId.value == null) {
      _showError('Vui lòng chọn Xã/Phường');
      return false;
    }

    final role = selectedRole.value;

    if (role == 'company' || role == 'store') {
      if (taxCodeController.text.trim().isEmpty) {
        _showError('Vui lòng nhập Mã số thuế');
        return false;
      }
    }

    if (role == 'store') {
      if (bankIdController.text.trim().isEmpty ||
          bankAccountNoController.text.trim().isEmpty ||
          bankAccountNameController.text.trim().isEmpty) {
        _showError('Vui lòng nhập đầy đủ thông tin Ngân hàng');
        return false;
      }
    }

    return true;
  }

  Future<void> submitRegister() async {
    if(!validateStep2())
      return;
    isLoading.value = true;

    Map<String, dynamic> requestData = {
      'phone': phoneController.text.trim(),
      'password': passwordController.text.trim(),
      'first_name': firstNameController.text.trim(),
      'last_name': lastNameController.text.trim(),
      'province_id': selectedProvinceId.value,
      'commune_id': selectedCommuneId.value,
      'address_detail': addressDetailController.text.trim(),
      'role': selectedRole.value,
    };
    String endpoint = '';

    if (selectedRole.value == 'farmer') {
      endpoint = '/farmers/';

    } else if (selectedRole.value == 'company') {
      endpoint = '/companies/';
      requestData.addAll({
        'tax_code': taxCodeController.text.trim(),
        'description': descriptionController.text.trim(),
      });

    } else if (selectedRole.value == 'store') {
      endpoint = '/stores/';
      requestData.addAll({
        'tax_code': taxCodeController.text.trim(),
        'description': descriptionController.text.trim(),
        'bank_id': bankIdController.text.trim(),
        'bank_account_no': bankAccountNoController.text.trim(),
        'bank_account_name': bankAccountNameController.text.trim(),
      });
    }

    try {
      final response = await dio.post(
        '$ApiConstants.baseUrl$endpoint',
        data: requestData,
      );

      if ( response.statusCode == 201) {
        Get.snackbar(
          'Thành công',
          'Đăng ký tài khoản hoàn tất!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );

        await Future.delayed(const Duration(milliseconds: 1500));
        Get.offAllNamed(AppRoutes.login);
      }

    } on DioException catch (e) {
      String errorMsg = 'Đã có lỗi xảy ra, vui lòng thử lại sau.';

      if (e.response != null && e.response?.data != null) {
        print('Lỗi từ server: ${e.response?.data}');
      }

      Get.snackbar(
        'Đăng ký thất bại',
        errorMsg,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể kết nối đến máy chủ');
    } finally {
      isLoading.value = false;
    }
  }
  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    addressDetailController.dispose();
    taxCodeController.dispose();
    descriptionController.dispose();
    bankIdController.dispose();
    bankAccountNoController.dispose();
    bankAccountNameController.dispose();
    super.onClose();
  }
}