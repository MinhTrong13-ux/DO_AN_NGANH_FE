import 'package:agritech_app/core/network/api_client.dart';
import 'package:agritech_app/features/store/controllers/products_postAndUpdate_controller.dart';
import 'package:agritech_app/features/store/views/products_postAndUpdate_screen.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import 'package:flutter/material.dart';

class ProductController extends GetxController {
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var productList = <Map<String, dynamic>>[].obs;
  var searchQuery = ''.obs;
  var currentPage = 1.obs;
  var hasNext = false.obs;
  var hasPrevious = false.obs;
 final Dio _dio = ApiClient.instance;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
    debounce(searchQuery, (query) {
      fetchProducts(search: query,page:1);
    }, time: const Duration(milliseconds: 500));
  }

  Future<void> fetchProducts({String search = '', int page = 1}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final queryParams = <String, dynamic>{'page': page};
      if (search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dio.get(ApiConstants.getMyProducts,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> rawData = response.data['results'];
        hasNext.value = response.data['next'] != null;
        hasPrevious.value = response.data['previous'] != null;
        currentPage.value = page;
        productList.assignAll(rawData.cast<Map<String, dynamic>>());
      }
    } on DioException catch (e) {
      print('Lỗi lấy sản phẩm (Server): ${e.response?.statusCode} - ${e.response?.data}');
    } catch (e) {
      errorMessage.value = 'Đã xảy ra lỗi không xác định. Vui lòng thử lại.';
      print("Lỗi nội bộ: $e");
    } finally {
      isLoading.value = false;
    }
  }
  void onSearchChanged(String query) {
    searchQuery.value = query;
  }
  void goToPage(int page) {
    if (page > 0) {
      fetchProducts(search: searchQuery.value, page: page);
    }
  }
  Future<void> deleteProduct(int id) async {
    try {
      final response = await _dio.delete(ApiConstants.deleteProduct(id));
      if (response.statusCode == 204) {
        Get.snackbar(
          'Thành công',
          'Đã xóa sản phẩm',
          backgroundColor: Colors.green[100],
          colorText: Colors.green[900],
        );
        fetchProducts(search: searchQuery.value, page: currentPage.value);      }
    } catch (e) {
      print('Lỗi xóa sản phẩm: $e');
      Get.snackbar(
        'Lỗi',
        'Không thể xóa sản phẩm',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }
  void goToUpdateProduct(Map<String, dynamic> product) async {
    if (Get.isRegistered<ProductFormController>()) {
      Get.delete<ProductFormController>();
    }
    var result = await Get.to(() => ProductFormScreen(), arguments: {'product': product});
    if (result == true) {
      fetchProducts();
    }
  }
}