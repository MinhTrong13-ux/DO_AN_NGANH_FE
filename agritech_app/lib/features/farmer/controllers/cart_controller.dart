import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';

class CartController extends GetxController {
  var cartItems = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var isCheckingOut = false.obs;

  final Dio _dio = Dio();
  final token = LocalStorage.getAccessToken();

  @override
  void onInit() {
    super.onInit();
    _setAuthHeader();
    fetchCart();
  }

  void _setAuthHeader() {
    if (token != null && token!.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  double get totalAmount {
    return cartItems.fold(0.0, (sum, item) {
      double price = double.tryParse(item['product_price']?.toString() ?? '0') ?? 0;
      int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      return sum + (price * quantity);
    });
  }

  int get totalItemsCount {
    return cartItems.fold(0, (sum, item) {
      int quantity = int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
      return sum + quantity;
    });
  }

  Future<void> fetchCart() async {
    try {
      isLoading.value = true;
      final response = await _dio.get(ApiConstants.getCart);
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        cartItems.value = data.map((item) => item as Map<String, dynamic>).toList();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải giỏ hàng: ${e.message}');
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    } finally {
      isLoading.value = false;
    }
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
        fetchCart();
      }
    } on DioException catch (e) {
      String errorMsg = e.response?.data['error'] ?? e.message ?? 'Lỗi kết nối';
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
        cartItems[index] = response.data as Map<String, dynamic>;
        cartItems.refresh();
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

  Future<void> checkout({String paymentMethod = 'banking', int? cropSeasonId}) async {
    if (cartItems.isEmpty) {
      Get.snackbar('Thông báo', 'Giỏ hàng của bạn đang trống');
      return;
    }

    try {
      isCheckingOut.value = true;
      Map<String, dynamic> body = {
        'from_cart': true,
        'payment_method': paymentMethod,
      };

      if (cropSeasonId != null) {
        body['crop_season_id'] = cropSeasonId;
      }

      final response = await _dio.post(
        ApiConstants.orders,
        data: body,
      );

      if (response.statusCode == 201) {
        cartItems.clear();
        Get.snackbar(
          'Thành công',
          'Đặt hàng thành công!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[50],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
      }
    } on DioException catch (e) {
      String errorMsg = e.response?.data['error'] ?? e.message ?? 'Thanh toán thất bại';
      Get.snackbar('Lỗi', errorMsg);
    } catch (e) {
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định: $e');
    } finally {
      isCheckingOut.value = false;
    }
  }

  String formatPrice(dynamic priceValue) {
    double price = double.tryParse(priceValue?.toString() ?? '0') ?? 0;
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }
}