import 'package:agritech_app/core/network/api_client.dart';
import 'package:agritech_app/features/store/controllers/products_postAndUpdate_controller.dart';
import 'package:agritech_app/features/store/views/products_postAndUpdate_screen.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import 'package:flutter/material.dart';

class ProductController extends GetxController {
  var isLoading = true.obs;
  var isFetchingMore = false.obs;
  var errorMessage = ''.obs;
  var productList = <Map<String, dynamic>>[].obs;
  var searchQuery = ''.obs;
  var currentPage = 1.obs;
  var hasNextPage = false.obs;

  final Dio _dio = ApiClient.instance;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
    debounce(searchQuery, (query) {
      searchProducts(query);
    }, time: const Duration(milliseconds: 500));
  }
  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage.value = 1;
    }

    try {
      if (currentPage.value == 1) {
        isLoading.value = true;
      } else {
        isFetchingMore.value = true;
      }

      errorMessage.value = '';

      final queryParams = <String, dynamic>{'page': currentPage.value};
      if (searchQuery.value.isNotEmpty) {
        queryParams['search'] = searchQuery.value;
      }

      final response = await _dio.get(
        ApiConstants.getMyProducts,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> rawData = response.data['results'];
        hasNextPage.value = response.data['next'] != null;

        final newItems = rawData.cast<Map<String, dynamic>>();

        if (currentPage.value == 1) {
          productList.assignAll(newItems);
        } else {
          productList.addAll(newItems);
        }
      }
    } on DioException catch (e) {
      print('Lỗi lấy sản phẩm (Server): ${e.response?.statusCode} - ${e.response?.data}');
    } catch (e) {
      errorMessage.value = 'Đã xảy ra lỗi không xác định. Vui lòng thử lại.';
      print("Lỗi nội bộ: $e");
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }

  void loadMore() {
    if (hasNextPage.value && !isLoading.value && !isFetchingMore.value) {
      currentPage.value++;
      fetchProducts();
    }
  }
  void searchProducts(String query) {
    fetchProducts(isRefresh: true);
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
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
        productList.removeWhere((item) => item['id'] == id);
      }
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
      fetchProducts(isRefresh: true);
    }
  }
}