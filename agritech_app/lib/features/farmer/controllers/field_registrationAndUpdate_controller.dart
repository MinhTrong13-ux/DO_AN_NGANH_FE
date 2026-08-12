import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/constants/api_constants.dart';
import '../../../shared/controllers/location_mixin.dart';

class FieldRegistrationController extends GetxController with LocationMixin {
  final formKey = GlobalKey<FormState>();

  final fieldNameController = TextEditingController();
  final areaController = TextEditingController();
  final addressDetailController = TextEditingController();

  var selectedUnit = Rxn<String>();
  var selectedImage = Rxn<File>();

  var isUpdate = false.obs;
  var isFetchingData = false.obs;
  var existingImageUrl = ''.obs;
  int? currentFieldId;

  var isLoading = false.obs;
  final ImagePicker _picker = ImagePicker();
  final Dio dio = Dio();

  @override
  Dio get dioClient => dio;

  final List<Map<String, dynamic>> unitChoices = [
    {'id': 'BIG', 'name': 'Công tầm lớn (1.296 m²)'},
    {'id': 'SMALL', 'name': 'Công tầm nhỏ (1.000 m²)'},
    {'id': 'HECTA', 'name': 'Hecta'},
  ];

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    if (Get.arguments != null && Get.arguments['fieldId'] != null) {
      isUpdate.value = true;
      currentFieldId = Get.arguments['fieldId'];
      _loadExistingFieldData(currentFieldId!);
    } else {
      isUpdate.value = false;
      fetchProvinces();
    }
  }

  void _setupDioHeader() {
    String? token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> _loadExistingFieldData(int id) async {
    isFetchingData.value = true;
    try {
      _setupDioHeader();
      final response = await dio.get(ApiConstants.getFieldDetail(id));

      if (response.statusCode == 200) {
        final data = response.data;
        fieldNameController.text = data['field_name'] ?? '';
        areaController.text = data['area']?.toString() ?? '';
        selectedUnit.value = data['unit'];
        addressDetailController.text = data['address_detail'] ?? '';

        if (data['image'] != null && data['image'].toString().isNotEmpty) {
          String imgPath = data['image'].toString();
          existingImageUrl.value = imgPath.startsWith('http')
              ? imgPath
              : '${ApiConstants.baseUrl}$imgPath';
        }
        int? pId = int.tryParse(data['province']?.toString() ?? '');
        int? cId = int.tryParse(data['commune']?.toString() ?? '');

        await fetchProvinces(
          initialProvinceId: pId,
          initialCommuneId: cId,
        );
      }
    } catch (e) {
      print('Lỗi lấy chi tiết ruộng: $e');
      Get.snackbar('Lỗi', 'Không thể tải thông tin ruộng');
    } finally {
      isFetchingData.value = false;
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }

  void removeImage() {
    selectedImage.value = null;
    existingImageUrl.value = '';
  }

  Future<void> submitField() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedUnit.value == null || selectedProvinceId.value == null || selectedCommuneId.value == null) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng chọn đầy đủ Đơn vị, Tỉnh và Xã',
          backgroundColor: Colors.red[600], colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      _setupDioHeader();

      Map<String, dynamic> requestData = {
        'field_name': fieldNameController.text.trim(),
        'area': double.tryParse(areaController.text.trim()) ?? 0,
        'unit': selectedUnit.value,
        'province': selectedProvinceId.value,
        'commune': selectedCommuneId.value,
        'address_detail': addressDetailController.text.trim(),
      };

      if (selectedImage.value != null) {
        requestData['image'] = await MultipartFile.fromFile(
          selectedImage.value!.path,
          filename: selectedImage.value!.path.split('/').last,
        );
      }

      FormData formData = FormData.fromMap(requestData);

      if (isUpdate.value) {
        final response = await dio.patch(ApiConstants.updateField(currentFieldId!), data: formData);
        if (response.statusCode == 200) {
          Get.back(result: true);
          Get.snackbar('Thành công', 'Cập nhật thông tin ruộng thành công',
              backgroundColor: Colors.green, colorText: Colors.white);
          await Future.delayed(const Duration(milliseconds: 800));
          Get.back(result: true);
        }
      } else {
        final response = await dio.post(ApiConstants.createField, data: formData);
        if (response.statusCode == 201) {
          Get.snackbar('Thành công', 'Đăng ký ruộng mới thành công',
              backgroundColor: Colors.green, colorText: Colors.white);
          await Future.delayed(const Duration(milliseconds: 800));
          Get.back(result: true);
        }
      }
    } on DioException catch (e) {
      print('Lỗi submit ruộng: ${e.response?.data}');
      String msg = isUpdate.value ? 'Không thể cập nhật ruộng' : 'Không thể đăng ký ruộng mới';
      Get.snackbar('Lỗi', msg, backgroundColor: Colors.red[600], colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    fieldNameController.dispose();
    areaController.dispose();
    addressDetailController.dispose();
    super.onClose();
  }
}