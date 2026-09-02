import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class OrderStatus {
  static const Map<String, String> statusNames = {
    'pending': 'Đang tiếp nhận đơn',
    'waiting_payment': 'Chờ chuyển khoản',
    'confirmed': 'Đã xác nhận',
    'shipping': 'Đang giao hàng',
    'completed': 'Đã giao',
    'cancelled': 'Đã hủy đơn',
    'returned': 'Đã trả hàng',
  };

  static const Map<String, IconData> statusIcons = {
    'pending': Icons.assignment_outlined,
    'waiting_payment': Icons.payments_outlined,
    'confirmed': Icons.verified_outlined,
    'shipping': Icons.local_shipping_outlined,
    'completed': Icons.check_circle_outline,
    'cancelled': Icons.cancel_outlined,
    'returned': Icons.assignment_return_outlined,
  };

  static Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
      case 'waiting_payment': return const Color(0xFFB8860B);
      case 'confirmed':
      case 'shipping': return const Color(0xFF1976D2);
      case 'completed': return const Color(0xFF2E7D32);
      case 'cancelled':
      case 'returned': return const Color(0xFFD32F2F);
      default: return Colors.grey;
    }
  }
}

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

class ListOrderController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var isLoading = false.obs;
  var isFetchingMore = false.obs;
  var hasNextPage = true.obs;
  int currentPage = 1;
  var orders = <Map<String, dynamic>>[].obs;
  var selectedTabIndex = 0.obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders(isRefresh: true);
  }
  Future<void> fetchOrders({bool isRefresh = false}) async {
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

      String statusFilter = tabStatusMapping[selectedTabIndex.value]['status']!;
      Map<String, dynamic> queryParams = {'page': currentPage};

      if (statusFilter.isNotEmpty) {
        queryParams['status'] = statusFilter;
      }
      if (searchQuery.value.isNotEmpty) {
        queryParams['search'] = searchQuery.value;
      }

      final response = await _dio.get(ApiConstants.orders, queryParameters: queryParams);

      if (response.statusCode == 200) {
        final data = response.data;
        List<Map<String, dynamic>> newOrders = [];

        if (data is Map<String, dynamic> && data.containsKey('results')) {
          newOrders = List<Map<String, dynamic>>.from(data['results']);
          hasNextPage.value = data['next'] != null;
        } else if (data is List) {
          newOrders = List<Map<String, dynamic>>.from(data);
          hasNextPage.value = false;
        }

        if (isRefresh) {
          orders.assignAll(newOrders);
        } else {
          final existingIds = orders.map((e) => e['id']).toSet();
          final itemsToAdd = newOrders.where((item) => !existingIds.contains(item['id'])).toList();
          print("$orders");
          orders.addAll(itemsToAdd);
        }

        if (hasNextPage.value) {
          currentPage++;
        }
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách đơn hàng', backgroundColor: Colors.red[100]);
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }
  void loadMore() {
    if (hasNextPage.value && !isFetchingMore.value && !isLoading.value) {
      fetchOrders(isRefresh: false);
    }
  }
  void changeTab(int index) {
    if (selectedTabIndex.value == index) return;
    selectedTabIndex.value = index;
    fetchOrders(isRefresh: true);
  }
  void searchOrders(String query) {
    searchQuery.value = query;
    fetchOrders(isRefresh: true);
  }

  Future<bool> changeOrderStatus(int orderId, String newStatus) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      final response = await _dio.patch(ApiConstants.changeStatus(orderId), data: {'status': newStatus});
      Get.back();

      if (response.statusCode == 200) {
        Get.snackbar('Thành công', 'Cập nhật trạng thái thành công', backgroundColor: Colors.green[100], colorText: Colors.green[900]);
        fetchOrders(isRefresh: true);
        return true;
      } else {
        Get.snackbar('Thất bại', 'Có lỗi xảy ra!', backgroundColor: Colors.red[100]);
        return false;
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Thất bại', 'Sản phẩm đã giao không thể hủy hoặc bạn đang cố đi ngược lại quy trình vận đơn!', backgroundColor: Colors.red[100]);
      return false;
    }
  }
}