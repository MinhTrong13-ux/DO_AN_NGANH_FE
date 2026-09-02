import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:agritech_app/core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class CartController extends GetxController {
  var cartItems = <Map<String, dynamic>>[].obs;
  var groupedCartItems = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var isFetchingMore = false.obs;
  var hasNextPage = true.obs;
  int currentPage = 1;
  var selectedItemIds = <int>[].obs;
  final Dio _dio = ApiClient.instance;
  final ScrollController scrollController = ScrollController();

  bool get isAllSelected {
    return cartItems.isNotEmpty && selectedItemIds.length == cartItems.length;
  }

  @override
  void onInit() {
    super.onInit();
    ever(cartItems, (_) {
      _calculateGroupedItems();
    });

    fetchCart(isRefresh: true);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (hasNextPage.value && !isFetchingMore.value && !isLoading.value) {
        fetchCart(isRefresh: false);
      }
    }
  }
  Future<void> fetchCart({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasNextPage.value = true;
    }

    if (!hasNextPage.value || isFetchingMore.value) return;

    try {
      if (isRefresh) {
        isLoading.value = true;
      } else {
        isFetchingMore.value = true;
      }

      Map<String, dynamic> queryParams = {'page': currentPage};
      final response = await _dio.get(ApiConstants.getCart, queryParameters: queryParams);

      if (response.statusCode == 200) {
        List<dynamic> rawData = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;

        final newItems = rawData.map((item) => item as Map<String, dynamic>).toList();

        if (isRefresh) {
          cartItems.assignAll(newItems);
        } else {
          final existingIds = cartItems.map((e) => e['id']).toSet();
          final itemsToAdd = newItems.where((item) => !existingIds.contains(item['id'])).toList();
          cartItems.addAll(itemsToAdd);
        }
        if (response.data is Map && response.data['next'] != null) {
          currentPage++;
          hasNextPage.value = true;
        } else {
          hasNextPage.value = false;
        }
        selectedItemIds.removeWhere((id) => !cartItems.any((item) => item['id'] == id));
      }
    } catch (e) {
      debugPrint('Lỗi tải giỏ hàng: $e');
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }

  int _getStoreId(Map<String, dynamic> item) {
    final id = item['store_id'] ?? 0;
    return int.tryParse(id.toString()) ?? 0;
  }
  void _calculateGroupedItems() {
    Map<int, Map<String, dynamic>> groupedData = {};
    for (var item in cartItems) {
      int storeId = _getStoreId(item);
      String storeName = item['store_name'] ?? 'Cửa hàng khác';
      if (!groupedData.containsKey(storeId)) {
        groupedData[storeId] = {
          'store_id': storeId,
          'store_name': storeName,
          'items': <Map<String, dynamic>>[],
        };
      }
      groupedData[storeId]!['items'].add(item);
    }
    groupedCartItems.value = groupedData.values.toList();
  }
  List<Map<String, dynamic>> get groupedByStore => groupedCartItems;
  bool isStoreFullySelected(int storeId) {
    final storeItems = cartItems.where((item) => _getStoreId(item) == storeId);
    if (storeItems.isEmpty) return false;
    return storeItems.every((item) => selectedItemIds.contains(item['id']));
  }
  void toggleStoreSelection(int storeId, bool? value) {
    final isSelected = value ?? false;
    final storeItems = cartItems.where((item) => _getStoreId(item) == storeId);

    for (var item in storeItems) {
      int itemId = item['id'];
      if (isSelected && !selectedItemIds.contains(itemId)) {
        selectedItemIds.add(itemId);
      } else if (!isSelected && selectedItemIds.contains(itemId)) {
        selectedItemIds.remove(itemId);
      }
    }
  }

  double get totalAmount {
    final selectedItems = cartItems.where((item) => selectedItemIds.contains(item['id']));
    return selectedItems.fold(0.0, (sum, item) {
      double price = double.tryParse(item['product_price']?.toString() ?? '0') ?? 0;
      int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      return sum + (price * quantity);
    });
  }

  int get totalItemsCount {
    final selectedItems = cartItems.where((item) => selectedItemIds.contains(item['id']));
    return selectedItems.fold(0, (sum, item) {
      int quantity = int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
      return sum + quantity;
    });
  }

  void toggleSelectAll() {
    if (isAllSelected) {
      selectedItemIds.clear();
    } else {
      selectedItemIds.assignAll(cartItems.map((item) => item['id'] as int).toList());
    }
  }

  void toggleSelection(int cartItemId) {
    if (selectedItemIds.contains(cartItemId)) {
      selectedItemIds.remove(cartItemId);
    } else {
      selectedItemIds.add(cartItemId);
    }
  }

  void goToCheckout() {
    if (selectedItemIds.isEmpty) {
      Get.snackbar('Thông báo', 'Vui lòng chọn ít nhất 1 sản phẩm để thanh toán');
      return;
    }

    final selectedItems = cartItems.where((item) => selectedItemIds.contains(item['id'])).toList();
    final storeIds = selectedItems.map((item) => _getStoreId(item)).toSet();

    if (storeIds.length > 1) {
      Get.snackbar(
        'Chú ý',
        'Vui lòng chỉ chọn thanh toán các sản phẩm của CÙNG MỘT cửa hàng trong mỗi lần đặt.',
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade800,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    List<Map<String, dynamic>> checkoutData = selectedItems.map((item) {
      return {
        'cart_item_id': item['id'],
        'product_id': item['product'],
        'store_id': storeIds.first,
        'product_name': item['product_name'] ?? 'Sản phẩm',
        'product_image': item['image'],
        'price': item['product_price'] ?? 0,
        'quantity': item['quantity'],
      };
    }).toList();

    Get.toNamed(AppRoutes.checkout, arguments: checkoutData);
  }

  Future<void> addToCart(int productId, {int quantity = 1}) async {
    try {
      final response = await _dio.post(
        ApiConstants.getCart,
        data: {
          'product_id': productId,
          'quantity': quantity,
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'Thành công',
          'Đã thêm sản phẩm vào giỏ hàng',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[50],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
        fetchCart(isRefresh: true);
      }
    } on DioException catch (e) {
      String errorMsg = 'Lỗi kết nối';

      if (e.response != null) {
        if (e.response?.statusCode == 500) {
          errorMsg = 'Lỗi hệ thống máy chủ (500)';
        } else if (e.response?.data is Map<String, dynamic>) {
          errorMsg = (e.response?.data as Map<String, dynamic>)['error'] ?? 'Lỗi không xác định từ server';
        } else {
          errorMsg = e.message ?? 'Lỗi kết nối mạng';
        }
      } else {
        errorMsg = e.message ?? 'Không thể kết nối đến máy chủ';
      }

      Get.snackbar('Lỗi', 'Không thể thêm sản phẩm: $errorMsg');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    }
  }

  Future<void> updateQuantity(int itemId, int newQuantity) async {
    if (newQuantity < 1) return;
    int index = cartItems.indexWhere((item) => item['id'] == itemId);
    if (index == -1) return;
    int oldQuantity = cartItems[index]['quantity'];
    cartItems[index]['quantity'] = newQuantity;
    cartItems.refresh();

    try {
      final response = await _dio.patch(
        ApiConstants.updateCart(itemId),
        data: {'quantity': newQuantity},
      );
      if (response.statusCode == 200) {
        Get.snackbar('Thành công', 'Đã cập nhật số lượng');
      }
    } on DioException catch (e) {
      cartItems[index]['quantity'] = oldQuantity;
      cartItems.refresh();
      String errorMsg = e.response?.data['error'] ?? e.message ?? 'Lỗi cập nhật';
      Get.snackbar('Lỗi', 'Không thể cập nhật số lượng: $errorMsg');
    } catch (e) {
      cartItems[index]['quantity'] = oldQuantity;
      cartItems.refresh();
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    }
  }

  Future<void> removeItem(int itemId) async {
    try {
      final response = await _dio.delete(ApiConstants.deleteCart(itemId));
      if (response.statusCode == 200 || response.statusCode == 204) {
        cartItems.removeWhere((item) => item['id'] == itemId);
        selectedItemIds.remove(itemId);
        Get.snackbar(
          'Thành công',
          'Đã xóa sản phẩm khỏi giỏ hàng',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[50],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể xóa sản phẩm: ${e.message}');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      isLoading.value = true;
      final response = await _dio.delete(ApiConstants.deleteAllCart());
      if (response.statusCode == 200) {
        cartItems.clear();
        selectedItemIds.clear();
        Get.snackbar(
          'Thành công',
          'Đã dọn sạch giỏ hàng',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[50],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể xóa giỏ hàng: ${e.message}');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String formatPrice(dynamic priceValue) {
    double price = double.tryParse(priceValue?.toString() ?? '0') ?? 0;
    final formatter = NumberFormat.decimalPattern('vi_VN');
    return formatter.format(price);
  }
}