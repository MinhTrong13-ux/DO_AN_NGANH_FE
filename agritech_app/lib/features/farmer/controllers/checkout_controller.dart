import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:agritech_app/core/routes/app_routes.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/local_storage.dart';
import '../views/qr_payment.dart';

class CheckoutController extends GetxController {
  var checkoutItems = <Map<String, dynamic>>[].obs;
  var selectedPaymentMethod = 1.obs;
  var isProcessing = false.obs;
  var cropSeasons = <Map<String, dynamic>>[].obs;
  var isLoadingSeasons = false.obs;
  var selectedCropSeason = Rxn<Map<String, dynamic>>();
  final Dio _dio = ApiClient.instance;

  @override
  void onInit() {
    super.onInit();
    _loadItems();
    fetchCropSeasons();
  }

  void _loadItems() {
    if (Get.arguments != null && Get.arguments is List) {
      List<dynamic> items = Get.arguments;
      print("Dữ liệu checkout: $items");
      checkoutItems.value = List<Map<String, dynamic>>.from(Get.arguments);
    }
  }

  Future<void> fetchCropSeasons() async {
    isLoadingSeasons.value = true;
    try {
      final response = await _dio.get(ApiConstants.getCrops);
      if (response.statusCode == 200) {
        final List<dynamic> rawList = response.data is List ? response.data : [];
        final ongoingSeasons = rawList.where((item) {
          if (item is! Map) return false;
          final String status = item['status']?.toString().toUpperCase() ?? '';
          return status == 'ONGOING';
        }).map((e) => Map<String, dynamic>.from(e as Map)).toList();

        cropSeasons.value = ongoingSeasons;
      }
    } on DioException catch (e) {
      print('Lỗi tải danh sách mùa vụ: ${e.response?.data}');
      cropSeasons.clear();
    } catch (e) {
      print('Lỗi không xác định khi tải mùa vụ: $e');
      cropSeasons.clear();
    } finally {
      isLoadingSeasons.value = false;
    }
  }

  double get totalAmount {
    double total = 0;
    for (var item in checkoutItems) {
      double price = double.tryParse(item['price']?.toString() ?? '0') ?? 0;
      int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 0;
      total += price * quantity;
    }
    return total;
  }

  void selectPaymentMethod(int index) {
    selectedPaymentMethod.value = index;
  }

  Future<void> confirmCheckout() async {
    if (checkoutItems.isEmpty) return;
    if (selectedCropSeason.value == null) {
      Get.snackbar(
        'Thiếu thông tin',
        'Vui lòng chọn Mùa vụ trước khi đặt hàng!',
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    isProcessing.value = true;

    try {
      final int? storeId = int.tryParse(checkoutItems.firstOrNull?['store_id']?.toString() ?? '');
      final int? farmerId = int.tryParse(LocalStorage.getUserId()?.toString() ?? '');
      final Map<String, dynamic> payload = {
        'farmer': farmerId,
        'store_id': storeId,
        'payment_method': _getPaymentMethodString(selectedPaymentMethod.value),
        'total': totalAmount.toStringAsFixed(2),
        'crop_season_id': selectedCropSeason.value != null
            ? int.tryParse(selectedCropSeason.value!['id'].toString())
            : null,
        'items': checkoutItems.map((item) => {
          'product_id': item['product_id'],
          'quantity': int.tryParse(item['quantity']?.toString() ?? '1') ?? 1,
          'price': item['price'],
        }).toList(),
      };

      final response = await _dio.post(ApiConstants.orders, data: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final String? qrUrl = data['qr_url'];
        final int orderId = data['order_id'] ?? data['id'] ?? 0;
        final String orderCode ='DH_$orderId';

        if (selectedPaymentMethod.value == 2 && qrUrl != null && qrUrl.isNotEmpty) {
          isProcessing.value = false;
          Get.dialog(
            QrPaymentDialog(
              qrUrl: qrUrl,
              orderCode: orderCode,
              amount: totalAmount,
              onCheckPayment: () => _onPaymentSuccess(),
            ),
            barrierDismissible: false,
          );
        } else {
          _onPaymentSuccess();
        }
      }
    } on DioException catch (e) {
      print('Lỗi API Order: ${e.response?.data}');
      Get.snackbar('Lỗi', e.response?.data?['detail'] ?? 'Thanh toán thất bại, vui lòng thử lại!');
    } catch (e) {
      print('Lỗi không xác định: $e');
      Get.snackbar('Lỗi', 'Thanh toán thất bại, vui lòng thử lại!');
    } finally {
      isProcessing.value = false;
    }
  }

  void _onPaymentSuccess() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    checkoutItems.clear();
    Get.offAllNamed(AppRoutes.store);
    Get.snackbar(
      'Đặt hàng thành công',
      'Đơn hàng đã được gửi! Cửa hàng sẽ kiểm tra tài khoản và xác nhận cho bạn.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  String _getPaymentMethodString(int index) {
    switch (index) {
      case 0:
        return 'debt';
      case 1:
        return 'cash';
      case 2:
        return 'banking';
      default:
        return 'cash';
    }
  }
}