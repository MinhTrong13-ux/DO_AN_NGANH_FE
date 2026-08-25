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
  var currentPage = 1.obs;
  var hasNext = false.obs;
  var hasPrevious = false.obs;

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

  Future<void> fetchOrders({int page = 1}) async {
    try {
      isLoading.value = true;
      currentPage.value = page;

      String statusFilter = tabStatusMapping[selectedTabIndex.value]['status']!;
      Map<String, dynamic> queryParams = {'page': page};
      if (statusFilter.isNotEmpty) queryParams['status'] = statusFilter;

      final response = await _dio.get(ApiConstants.orders, queryParameters: queryParams);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data.containsKey('results')) {
          orders.value = List<Map<String, dynamic>>.from(data['results']);
          hasNext.value = data['next'] != null;
          hasPrevious.value = data['previous'] != null;
        } else if (data is List) {
          orders.value = List<Map<String, dynamic>>.from(data);
          hasNext.value = hasPrevious.value = false;
        }
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách đơn hàng', backgroundColor: Colors.red.shade50);
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    if (selectedTabIndex.value == index) return;
    selectedTabIndex.value = index;
    fetchOrders(page: 1);
  }
  void goToPage(int page) {
    if (page > 0) fetchOrders(page: page);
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

  Future<void> handleOrderAction(int orderId, String actionPath, String successMsg) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      final response = await _dio.post(actionPath);
      Get.back();

      if (response.statusCode == 200) {
        Get.snackbar('Thành công', successMsg, backgroundColor: Colors.green.shade50, colorText: Colors.green.shade800);
        fetchOrders(page: currentPage.value);
      }
    } on DioException catch (e) {
      Get.back();
      String errorMsg = e.response?.data['error'] ?? 'Thao tác thất bại';
      Get.snackbar('Lỗi', errorMsg, backgroundColor: Colors.red.shade50, colorText: Colors.red);
    }
  }
  void cancelOrder(int orderId) => handleOrderAction(orderId, ApiConstants.cancelOrder(orderId), 'Đã hủy đơn hàng thành công');
  void returnOrder(int orderId) => handleOrderAction(orderId, ApiConstants.returnOrder(orderId), 'Đã hoàn trả hàng thành công');
}