import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';
import 'profile_controller.dart';
import 'location_mixin.dart';
import 'bank_mixin.dart';

class UpdateProfileController extends GetxController with LocationMixin, BankMixin {
  final ProfileController profileController = Get.find<ProfileController>();
  String currentRole = 'farmer';
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  late TextEditingController emailController;
  late TextEditingController taxCodeController;
  late TextEditingController descriptionController;
  late TextEditingController bankAccountNoController;
  late TextEditingController bankAccountNameController;

  var selectedImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  var isLoading = false.obs;
  var isSubmitting = false.obs;

  @override
  dio.Dio get dioClient => profileController.dio;

  @override
  void onInit() {
    super.onInit();

    currentRole = (LocalStorage.getRole() ?? 'farmer').toLowerCase();

    String fullName = profileController.fullName;
    nameController = TextEditingController(text: fullName);
    phoneController = TextEditingController(text: profileController.phoneNo.value);
    addressController = TextEditingController(text: profileController.addressDetail.value);
    emailController = TextEditingController(text: profileController.email.value);

    taxCodeController = TextEditingController(text: profileController.taxCode.value);
    descriptionController = TextEditingController(text: profileController.description.value);
    bankAccountNoController = TextEditingController(text: profileController.bankAccountNo.value);
    bankAccountNameController = TextEditingController(text: profileController.bankAccountName.value);

    int? currentBankId = int.tryParse(profileController.bankId.value.toString());

    isLoading.value = true;

    Future.wait([
      fetchProvinces(
        initialProvinceName: profileController.province.value,
        initialCommuneName: profileController.commune.value,
      ),
      fetchBanks(initialBankId: currentBankId),
    ]).then((_) {
      isLoading.value = false;
    });
  }

  bool isValidEmail(String email) {
    if (email.isEmpty) return true;
    final RegExp emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
    return emailRegex.hasMatch(email);
  }

  bool isValidPhone(String phone) {
    if (phone.isEmpty) return false;
    final RegExp phoneRegex = RegExp(r"^(0|\+84)[3|5|7|8|9][0-9]{8}$");
    return phoneRegex.hasMatch(phone);
  }

  bool isValidTaxCode(String taxCode) {
    if (taxCode.isEmpty) return false;
    final RegExp taxRegex = RegExp(r'^\d{10}(-\d{3})?$');
    return taxRegex.hasMatch(taxCode);
  }

  bool isValidBankAccountNo(String accountNo) {
    if (accountNo.isEmpty) return true;
    final RegExp accountRegex = RegExp(r'^\d{6,20}$');
    return accountRegex.hasMatch(accountNo);
  }

  bool isValidBankAccountName(String accountName) {
    if (accountName.isEmpty) return true;
    final RegExp nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    return nameRegex.hasMatch(accountName);
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
      );
      if (image != null) {
        selectedImage.value = File(image.path);
      }
    } catch (e) {
      print("Lỗi chọn ảnh: $e");
      Get.snackbar('Lỗi', 'Không thể chọn ảnh lúc này');
    }
  }

  String _getUpdateApiUrl(int userId) {
    if (currentRole == 'company') {
      return ApiConstants.getCompanyProfile(userId);
    } else if (currentRole == 'store') {
      return ApiConstants.getStoreProfile(userId);
    }
    return ApiConstants.getFarmerProfile(userId);
  }

  void _showError(String message) {
    Get.snackbar(
      'Lỗi nhập liệu',
      message,
      backgroundColor: Colors.red[600],
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  Future<void> updateProfile() async {
    if (profileController.userId == null) return;

    String currentEmail = emailController.text.trim();
    String currentPhone = phoneController.text.trim();
    String taxCode = taxCodeController.text.trim();
    String bankAccountNo = bankAccountNoController.text.trim();
    String bankAccountName = bankAccountNameController.text.trim().toUpperCase();

    if (currentEmail.isNotEmpty && !isValidEmail(currentEmail)) {
      _showError('Email không hợp lệ (VD: abc@gmail.com)');
      return;
    }
    if (!isValidPhone(currentPhone)) {
      _showError('Số điện thoại không hợp lệ');
      return;
    }

    if (currentRole == 'company' || currentRole == 'store') {
      if (!isValidTaxCode(taxCode)) {
        _showError('Mã số thuế phải là 10 số (hoặc 10 số - 3 số chi nhánh)');
        return;
      }
    }

    if (currentRole == 'store') {
      if (selectedBankId.value == null) {
        _showError('Vui lòng chọn ngân hàng');
        return;
      }
      if (bankAccountNo.isEmpty || !isValidBankAccountNo(bankAccountNo)) {
        _showError('Số tài khoản ngân hàng không hợp lệ (gồm 6-20 chữ số)');
        return;
      }
      if (bankAccountName.isEmpty || !isValidBankAccountName(bankAccountName)) {
        _showError('Tên chủ tài khoản phải là TIẾNG VIỆT VIẾT HOA KHÔNG DẤU');
        return;
      }
    }

    isSubmitting.value = true;
    try {
      String fullName = nameController.text.trim();
      List<String> nameParts = fullName.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
      String firstName = nameParts.isNotEmpty ? nameParts.last : '';
      String lastName = nameParts.length > 1
          ? nameParts.sublist(0, nameParts.length - 1).join(' ')
          : '';

      Map<String, dynamic> updateData = {
        'first_name': firstName,
        'last_name': lastName,
        'phone': currentPhone,
        'email': currentEmail,
        'address_detail': addressController.text.trim(),
      };

      if (selectedProvinceId.value != null) {
        updateData['province'] = selectedProvinceId.value;
      }
      if (selectedCommuneId.value != null) {
        updateData['commune'] = selectedCommuneId.value;
      }

      if (currentRole == 'company' || currentRole == 'store') {
        updateData['tax_code'] = taxCode;
        updateData['description'] = descriptionController.text.trim();
      }

      if (currentRole == 'store') {
        updateData['bank'] = selectedBankId.value;
        updateData['bank_account_no'] = bankAccountNo;
        updateData['bank_account_name'] = bankAccountName;
      }

      dio.FormData formData = dio.FormData.fromMap(updateData);

      if (selectedImage.value != null) {
        String filePath = selectedImage.value!.path;
        String fileName = filePath.split('/').last;
        formData.files.add(MapEntry(
          'avatar',
          await dio.MultipartFile.fromFile(filePath, filename: fileName),
        ));
      }

      String apiUrl = _getUpdateApiUrl(profileController.userId!);

      final response = await profileController.dio.patch(
        apiUrl,
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await profileController.fetchUserProfile();
        Get.back();
        Get.snackbar(
          'Thành công',
          'Cập nhật thông tin thành công!',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("Lỗi cập nhật profile: $e");
      String serverErrorMsg = 'Không thể cập nhật thông tin';

      if (e is dio.DioException && e.response?.data != null) {
        final data = e.response?.data;
        print("Chi tiết từ backend: $data");

        if (data is Map) {
          final firstEntry = data.entries.first;
          if (firstEntry.value is List && (firstEntry.value as List).isNotEmpty) {
            serverErrorMsg = '${firstEntry.key}: ${(firstEntry.value as List).first}';
          }
        }
      }

      Get.snackbar(
        'Thất bại',
        serverErrorMsg,
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    emailController.dispose();

    taxCodeController.dispose();
    descriptionController.dispose();
    bankAccountNoController.dispose();
    bankAccountNameController.dispose();

    super.onClose();
  }
}