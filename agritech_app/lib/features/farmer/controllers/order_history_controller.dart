import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class OrderHistoryController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var isLoading = false.obs;
  var orders = <Map<String, dynamic>>[].obs;
  var selectedTabIndex = 0.obs;

  final List<Map<String, String>> tabStatusMapping = [
    {'tab': 'Tất cả', 'status': ''},
    {'tab': 'Đang tiếp nhận', 'status': 'pending'},
    {'tab': 'Chờ chuyển khoản', 'status': 'waiting_payment'},
    {'tab': 'Đã xác nhận', 'status': 'confirmed'},
    {'tab': 'Đang giao', 'status': 'shipping'},
    {'tab': 'Đã giao', 'status': 'completed'},
    {'tab': 'Đã hủy', 'status': 'cancelled'},
    {'tab': 'Đã trả', 'status': 'returned'},
  ];
  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      final response = await _dio.get(ApiConstants.orders);
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        orders.value = data.map((e) => e as Map<String, dynamic>).toList();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách đơn hàng');
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredOrders {
    String currentFilter = tabStatusMapping[selectedTabIndex.value]['status']!;
    if (currentFilter.isEmpty) return orders;
    return orders.where((order) => order['status'] == currentFilter).toList();
  }
  String getStatusText(String status) {
    switch (status) {
      case 'pending': return 'Đang tiếp nhận đơn';
      case 'waiting_payment': return 'Chờ chuyển khoản';
      case 'confirmed': return 'Đã xác nhận';
      case 'shipping': return 'Đang giao hàng';
      case 'completed': return 'Đã giao';
      case 'cancelled': return 'Đã hủy đơn';
      case 'returned': return 'Đã trả hàng';
      default: return 'Không xác định';
    }
  }
  Future<void> cancelOrder(int orderId) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      final response = await _dio.post(ApiConstants.cancelOrder(orderId));
      Get.back();
      if (response.statusCode == 200) {
        Get.snackbar(
          'Thành công',
          'Đã hủy đơn hàng thành công',
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade800,
        );
        fetchOrders();
      }
    } on DioException catch (e) {
      Get.back();
      String errorMsg = e.response?.data['error'] ?? 'Không thể hủy đơn hàng';
      Get.snackbar('Lỗi', errorMsg, backgroundColor: Colors.red.shade50, colorText: Colors.red);
    }
  }
  Future<void> returnOrder(int orderId) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);

      final response = await _dio.post(ApiConstants.returnOrder(orderId));

      Get.back();
      if (response.statusCode == 200) {
        Get.snackbar(
          'Thành công',
          'Đã hoàn trả hàng thành công',
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade800,
        );
        fetchOrders();
      }
    } on DioException catch (e) {
      Get.back();
      String errorMsg = e.response?.data['error'] ?? 'Không thể hoàn hàng';
      Get.snackbar('Lỗi', errorMsg, backgroundColor: Colors.red.shade50, colorText: Colors.red);
    }
  }
}