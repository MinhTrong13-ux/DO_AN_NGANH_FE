import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import 'cart_controller.dart';

class StoreController extends GetxController {
  int get cartItemCount => cartController.cartItems.length;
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
  final Dio _dio = ApiClient.instance;
  final CartController cartController = Get.put(CartController());
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    debounce(
      searchQuery,
          (String query) => fetchProducts(isRefresh: true),
      time: const Duration(milliseconds: 500),
    );

    fetchCategories();
    fetchProducts(isRefresh: true);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (hasNextPage.value && !isFetchingMore.value && !isLoadingProducts.value) {
        fetchProducts(isRefresh: false);
      }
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
      queryParams['ordering'] = isPriceAscending.value ? 'price' : '-price';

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
    fetchProducts(isRefresh: true);
  }

  void addToCart(int productId, {int quantity = 1}) {
    cartController.addToCart(productId, quantity: quantity);
  }
  void goToCart() {
    Get.toNamed(AppRoutes.cart);
  }
  void goToOrderHistory() {
    Get.toNamed(AppRoutes.orderHistory);
  }
  void buyNow(Map<String, dynamic> product) {
    Get.toNamed(AppRoutes.checkout, arguments: [
      {
        'product_image': product['image'],
        'product_id': product['id'],
        'product_name': product['name'],
        'price': product['price'],
        'quantity': 1,
        'store_id': product['store'] ?? product['store_id'],
      }
    ]);
  }

  String formatPrice(String priceString) {
    double price = double.tryParse(priceString) ?? 0;
    final formatter = NumberFormat.decimalPattern('vi_VN');
    return formatter.format(price);
  }
}