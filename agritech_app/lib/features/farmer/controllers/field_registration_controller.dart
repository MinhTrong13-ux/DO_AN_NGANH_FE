import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/constants/api_constants.dart';

class FieldRegistrationController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final fieldNameController = TextEditingController();
  final areaController = TextEditingController();
  final addressDetailController = TextEditingController();

  var selectedProvinceId = Rxn<int>();
  var selectedCommuneId = Rxn<int>();
  var selectedUnit = Rxn<String>();
  var selectedImage = Rxn<File>();

  var provinces = <Map<String, dynamic>>[].obs;
  var communes = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  final ImagePicker _picker = ImagePicker();
  final Dio dio = Dio();

  final List<Map<String, dynamic>> unitChoices = [
    {'id': 'BIG', 'name': 'Công tầm lớn (1.296 m²)'},
    {'id': 'SMALL', 'name': 'Công tầm nhỏ (1.000 m²)'},
    {'id': 'HECTA', 'name': 'Hecta'},
  ];

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    fetchProvinces();
  }

  void _setupDioHeader() {
    String? token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> fetchProvinces() async {
    try {
      _setupDioHeader();
      final response = await dio.get(ApiConstants.getProvinces);
      final List dynamicList = (response.data is Map && response.data.containsKey('results'))
          ? response.data['results']
          : response.data;

      final parsedData = dynamicList.map<Map<String, dynamic>>((item) {
        return {
          'id': int.tryParse(item['id']?.toString() ?? '0') ?? 0,
          'name': item['name'] ?? item['province_name'] ?? '',
        };
      }).toList();

      provinces.assignAll(parsedData);
    } catch (e) {
      print('Lỗi lấy Tỉnh: $e');
      Get.snackbar('Lỗi', 'Không thể tải danh sách Tỉnh/Thành phố');
    }
  }

  Future<void> fetchCommunes(int provinceId) async {
    try {
      _setupDioHeader();
      final response = await dio.get(
        ApiConstants.getCommunes,
        queryParameters: {'province_id': provinceId},
      );

      final List dynamicList = (response.data is Map && response.data.containsKey('results'))
          ? response.data['results']
          : response.data;

      final parsedData = dynamicList.map<Map<String, dynamic>>((item) {
        return {
          'id': int.tryParse(item['id']?.toString() ?? '0') ?? 0,
          'name': item['name'] ?? item['commune_name'] ?? '',
        };
      }).toList();

      communes.assignAll(parsedData);
    } catch (e) {
      print('Lỗi lấy Xã: $e');
      Get.snackbar('Lỗi', 'Không thể tải danh sách Xã/Phường');
    }
  }

  void onProvinceChanged(int? newProvinceId) {
    if (newProvinceId != null) {
      selectedProvinceId.value = newProvinceId;
      selectedCommuneId.value = null;
      communes.clear();
      fetchCommunes(newProvinceId);
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }

  void removeImage() {
    selectedImage.value = null;
  }

  Future<void> submitField() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedUnit.value == null || selectedProvinceId.value == null || selectedCommuneId.value == null) {
      Get.snackbar('Lỗi', 'Vui lòng chọn đủ thông tin', backgroundColor: Colors.red, colorText: Colors.white);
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

      final response = await dio.post(ApiConstants.createField, data: formData);
      if (response.statusCode == 201 || response.statusCode == 200) {
        Get.snackbar('Thành công', 'Đăng ký ruộng mới thành công', backgroundColor: Colors.green, colorText: Colors.white);
        await Future.delayed(const Duration(seconds: 1));
        Get.back();
      }
    } on DioException catch (e) {
      print('Lỗi submit: ${e.response?.data}');
      Get.snackbar('Lỗi', 'Không thể đăng ký ruộng mới', backgroundColor: Colors.red, colorText: Colors.white);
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