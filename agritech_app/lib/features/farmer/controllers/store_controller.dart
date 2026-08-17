import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/local_storage.dart';
import 'cart_controller.dart';

class StoreController extends GetxController {
  var cartItemCount = 0.obs;
  var categories = <Map<String, dynamic>>[].obs;
  var products = <Map<String, dynamic>>[].obs;
  var isLoadingCategories = false.obs;
  var isLoadingProducts = false.obs;
  var isFetchingMore = false.obs;
  var hasNextPage = true.obs;
  int currentPage = 1;
  var selectedCategoryId = RxnInt();
  var searchQuery = ''.obs;
  var isPriceAscending = true.obs;
  final Dio _dio = Dio();
  final token = LocalStorage.getAccessToken();
  final CartController cartController = Get.put(CartController());

  @override
  void onInit() {
    super.onInit();
    _setAuthHeader();
    debounce(
      searchQuery,
          (String query) => fetchProducts(isRefresh: true),
      time: const Duration(milliseconds: 500),
    );

    fetchCategories();
    fetchProducts(isRefresh: true);
  }

  void _setAuthHeader() {
    if (token != null && token!.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> fetchCategories() async {
    try {
      isLoadingCategories.value = true;
      final response = await _dio.get(ApiConstants.getCategories);
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        categories.value = data.map((item) => item as Map<String, dynamic>).toList();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh mục: ${e.message}');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasNextPage.value = true;
    }
    if (!hasNextPage.value || isFetchingMore.value) return;
    try {
      if (isRefresh) {
        isLoadingProducts.value = true;
      } else {
        isFetchingMore.value = true;
      }

      Map<String, dynamic> queryParams = {'page': currentPage};
      if (selectedCategoryId.value != null) {
        queryParams['category'] = selectedCategoryId.value;
      }

      if (searchQuery.value.trim().isNotEmpty) {
        queryParams['search'] = searchQuery.value.trim();
      }

      final response = await _dio.get(
        ApiConstants.getProducts,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data['results'] as List<dynamic>;
        final newItems = data.map((item) => item as Map<String, dynamic>).toList();

        if (isRefresh) {
          products.value = newItems;
        } else {
          products.addAll(newItems);
        }
        if (response.data['next'] != null) {
          currentPage++;
          hasNextPage.value = true;
        } else {
          hasNextPage.value = false;
        }
        _applyCurrentSort();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải sản phẩm: ${e.message}');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    } finally {
      isLoadingProducts.value = false;
      isFetchingMore.value = false;
    }
  }

  void selectCategory(int? categoryId) {
    if (selectedCategoryId.value != categoryId) {
      selectedCategoryId.value = categoryId;
      fetchProducts(isRefresh: true);
    }
  }

  void sortProductsByPrice() {
    isPriceAscending.value = !isPriceAscending.value;
    _applyCurrentSort();
  }

  void _applyCurrentSort() {
    products.sort((a, b) {
      double priceA = double.tryParse(a['price']?.toString() ?? '0') ?? 0;
      double priceB = double.tryParse(b['price']?.toString() ?? '0') ?? 0;
      return isPriceAscending.value
          ? priceA.compareTo(priceB)
          : priceB.compareTo(priceA);
    });
  }

  void addToCart(int productId, {int quantity = 1}) {
    cartController.addToCart(productId, quantity: quantity);
  }
void goToCart() {
    Get.toNamed(AppRoutes.cart);
}
  void buyNow(String productName) {
    Get.snackbar(
      'Mua ngay',
      'Chuyển đến trang thanh toán cho: $productName',
      snackPosition: SnackPosition.TOP,
    );
  }

  String formatPrice(String priceString) {
    double price = double.tryParse(priceString) ?? 0;
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }
}