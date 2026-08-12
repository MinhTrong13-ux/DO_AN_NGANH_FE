import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';
import '../../../shared/controllers/location_mixin.dart';
import '../../../shared/controllers/bank_mixin.dart';

class RegisterController extends GetxController with LocationMixin, BankMixin {
  var currentStep = 1.obs;
  var selectedRole = 'farmer'.obs;
  var isLoading = false.obs;

  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final addressDetailController = TextEditingController();

  final taxCodeController = TextEditingController();
  final descriptionController = TextEditingController();
  final bankAccountNoController = TextEditingController();
  final bankAccountNameController = TextEditingController();

  final Dio _dio = Dio();

  @override
  Dio get dioClient => _dio;

  @override
  void onInit() {
    super.onInit();
    fetchProvinces();
    fetchBanks();
  }

  bool validateStep1() {
    String phone = phoneController.text.trim();
    String password = passwordController.text;

    if (phone.isEmpty) {
      _showError('Vui lòng nhập số điện thoại');
      return false;
    }
    final phoneRegex = RegExp(r'^0[0-9]{9}$');
    if (!phoneRegex.hasMatch(phone)) {
      _showError('Số điện thoại không hợp lệ (10 chữ số, bắt đầu bằng số 0)');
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
    if (password.contains(' ')) {
      _showError('Mật khẩu không được chứa khoảng trắng');
      return false;
    }

    return true;
  }

  void nextStep() {
    if (validateStep1()) {
      currentStep.value = 2;
    }
  }

  void previousStep() {
    currentStep.value = 1;
  }

  bool validateStep2() {
    String firstName = firstNameController.text.trim();
    String lastName = lastNameController.text.trim();
    String addressDetail = addressDetailController.text.trim();

    if (lastName.isEmpty || firstName.isEmpty) {
      _showError('Vui lòng nhập đầy đủ Họ và Tên đệm/Tên');
      return false;
    }
    final nameRegex = RegExp(r"^[a-zA-ZÀ-ỹ\s]+$");
    if (!nameRegex.hasMatch(firstName) || !nameRegex.hasMatch(lastName)) {
      _showError('Họ và Tên không được chứa số hoặc ký tự đặc biệt');
      return false;
    }

    if (selectedProvinceId.value == null) {
      _showError('Vui lòng chọn Tỉnh');
      return false;
    }
    if (selectedCommuneId.value == null) {
      _showError('Vui lòng chọn Xã');
      return false;
    }

    if (addressDetail.isEmpty) {
      _showError('Vui lòng nhập địa chỉ chi tiết');
      return false;
    }

    final role = selectedRole.value;

    if (role == 'company' || role == 'store') {
      String taxCode = taxCodeController.text.trim();
      if (taxCode.isEmpty) {
        _showError('Vui lòng nhập Mã số thuế');
        return false;
      }
      final taxRegex = RegExp(r'^\d{10}(-\d{3})?$');
      if (!taxRegex.hasMatch(taxCode)) {
        _showError('Mã số thuế không hợp lệ (Gồm 10 hoặc 13 chữ số)');
        return false;
      }
    }

    if (role == 'store') {
      String bankAccountNo = bankAccountNoController.text.trim();
      String bankAccountName = bankAccountNameController.text.trim();

      if (selectedBankId.value == null) {
        _showError('Vui lòng chọn Ngân hàng');
        return false;
      }

      if (bankAccountNo.isEmpty) {
        _showError('Vui lòng nhập Số tài khoản ngân hàng');
        return false;
      }
      if (!RegExp(r'^\d+$').hasMatch(bankAccountNo)) {
        _showError('Số tài khoản chỉ được chứa các chữ số');
        return false;
      }

      if (bankAccountName.isEmpty) {
        _showError('Vui lòng nhập Tên chủ tài khoản');
        return false;
      }
      if (!nameRegex.hasMatch(bankAccountName)) {
        _showError('Tên chủ tài khoản không hợp lệ');
        return false;
      }
    }

    return true;
  }

  Future<void> submitRegister() async {
    if (!validateStep2()) return;

    isLoading.value = true;

    Map<String, dynamic> requestData = {
      'phone': phoneController.text.trim(),
      'password': passwordController.text.trim(),
      'first_name': firstNameController.text.trim(),
      'last_name': lastNameController.text.trim(),
      'province': selectedProvinceId.value,
      'commune': selectedCommuneId.value,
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
        'bank': selectedBankId.value,
        'bank_account_no': bankAccountNoController.text.trim(),
        'bank_account_name': bankAccountNameController.text.trim(),
      });
    }

    try {
      final response = await _dio.post(
        '${ApiConstants.baseUrl}$endpoint',
        data: requestData,
      );

      if (response.statusCode == 201) {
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

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    addressDetailController.dispose();
    taxCodeController.dispose();
    descriptionController.dispose();
    bankAccountNoController.dispose();
    bankAccountNameController.dispose();
    super.onClose();
  }
}