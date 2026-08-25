import 'dart:io';
import 'package:agritech_app/core/network/api_client.dart';
import 'package:agritech_app/core/constants/api_constants.dart';
import 'package:agritech_app/features/store/controllers/store_home_controller.dart';
import 'package:agritech_app/features/store/controllers/store_main_controller.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProductFormController extends GetxController {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  var categories = <Map<String, dynamic>>[].obs;
  var selectedCategoryId = RxnInt();
  var isCategoriesLoading = true.obs;

  var selectedImage = Rxn<File>();
  var existingImageUrl = RxnString();
  var isUpdate = false.obs;
  var isSubmitting = false.obs;
  int? productId;

  final ImagePicker _picker = ImagePicker();
  final dio.Dio _dio = ApiClient.instance;

  @override
  void onInit() {
    super.onInit();
    fetchCategories().then((_) {
      _checkModeAndLoadData();
    });
  }

  Future<void> fetchCategories() async {
    try {
      isCategoriesLoading.value = true;
      final response = await _dio.get(ApiConstants.getCategories);
      if (response.statusCode == 200) {
        final List<dynamic> rawData = response.data;
        categories.assignAll(rawData.cast<Map<String, dynamic>>());
      }
    } on dio.DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách danh mục',
          backgroundColor: Colors.red[400], colorText: Colors.white);
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  void _checkModeAndLoadData() {
    if (Get.arguments != null && Get.arguments['product'] != null) {
      isUpdate.value = true;
      final product = Get.arguments['product'];

      productId = product['id'];
      nameController.text = product['name']?.toString() ?? '';
      priceController.text = product['price']?.toString() ?? '';
      stockController.text = product['stock']?.toString() ?? '';
      existingImageUrl.value = product['image'];

      if (product['category'] != null) {
        int? catId = int.tryParse(product['category'].toString());
        if (catId != null && categories.any((c) => c['id'] == catId)) {
          selectedCategoryId.value = catId;
        }
      }
    } else {
      isUpdate.value = false;
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        selectedImage.value = File(image.path);
        existingImageUrl.value = null;
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể chọn ảnh', backgroundColor: Colors.red[400], colorText: Colors.white);
    }
  }

  Future<void> submitForm() async {
    final name = nameController.text.trim();
    final priceStr = priceController.text.trim();
    final stockStr = stockController.text.trim();

    if (name.isEmpty || priceStr.isEmpty || stockStr.isEmpty) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng nhập đầy đủ tên, giá và số lượng',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }
    if (selectedCategoryId.value == null) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng chọn danh mục',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }
    if (!isUpdate.value && selectedImage.value == null) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng tải lên ảnh sản phẩm',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }

    try {
      isSubmitting.value = true;

      Map<String, dynamic> requestData = {
        'name': name,
        'category': selectedCategoryId.value,
        'price': double.parse(priceStr),
        'stock': int.parse(stockStr),
      };

      dio.FormData formData = dio.FormData.fromMap(requestData);
      if (selectedImage.value != null) {
        String filePath = selectedImage.value!.path;
        String fileName = filePath.split('/').last;
        formData.files.add(MapEntry(
          'image',
          await dio.MultipartFile.fromFile(filePath, filename: fileName),
        ));
      } else if (isUpdate.value && existingImageUrl.value != null) {
        formData.fields.add(MapEntry('image', existingImageUrl.value!));
      }

      dio.Response response;
      if (isUpdate.value) {
        response = await _dio.put(
          ApiConstants.updateProduct(productId!),
          data: formData,
        );
      } else {
        response = await _dio.post(
          ApiConstants.getProducts,
          data: formData,
        );
      }
      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 204) {
        if (Get.isRegistered<ProductController>()) {
          Get.find<ProductController>().fetchProducts();
        }
        clearForm();

        if (Get.isRegistered<StoreMainController>()) {
          Get.find<StoreMainController>().changeBottomNavIndex(0);
        }
        Get.back(result: true);
        Get.snackbar(
          'Thành công',
          isUpdate.value ? 'Cập nhật sản phẩm thành công!' : 'Đăng sản phẩm thành công!',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
        );
      }
    } on dio.DioException catch (e) {
      print("Lỗi API Product: ${e.response?.data}");
      String errorMsg = 'Không thể lưu sản phẩm. Vui lòng thử lại!';

      if (e.response?.statusCode == 400 && e.response?.data != null) {
        errorMsg = 'Lỗi dữ liệu: ${e.response?.data.toString()}';
      }
      Get.snackbar('Thất bại', errorMsg, backgroundColor: Colors.red[600], colorText: Colors.white);
    } catch (e) {
      print("Lỗi không xác định: $e");
    } finally {
      isSubmitting.value = false;
    }
  }
  void clearForm() {
    nameController.clear();
    priceController.clear();
    stockController.clear();
    selectedCategoryId.value = null;
    selectedImage.value = null;
    existingImageUrl.value = null;
  }
  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.onClose();
  }
}