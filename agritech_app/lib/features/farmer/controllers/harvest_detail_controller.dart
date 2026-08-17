import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';

class HarvestDetailController extends GetxController {
  final Dio dio = Dio();
  var isLoading = true.obs;
  var isSaving = false.obs;
  var harvestData = <String, dynamic>{}.obs;
  int? harvestId;
  final currencyFormatter = NumberFormat('#,###', 'vi_VN');
  var expenses = <Map<String, dynamic>>[].obs;
  var isExpensesLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      harvestId = Get.arguments['harvest_id'];
    }
    fetchHarvestDetail();
  }

  void _setupDioHeader() {
    final token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> fetchHarvestDetail() async {
    if (harvestId == null) {
      isLoading.value = false;
      Get.snackbar('Lỗi', 'Không tìm thấy ID phiếu thu hoạch!');
      return;
    }
    _setupDioHeader();
    isLoading.value = true;
    try {
      final url = ApiConstants.getHarvestDetail(harvestId!);
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        harvestData.value = response.data;
      }
    } on DioException catch (e) {
      print('Lỗi gọi API thu hoạch: ${e.response?.data}');
      Get.snackbar('Lỗi', 'Không thể kết nối đến máy chủ.');
    } catch (e) {
      print('Lỗi hệ thống: $e');
      Get.snackbar('Lỗi', 'Đã xảy ra lỗi không xác định.');
    } finally {
      isLoading.value = false;
    }
  }
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
  String get formattedTotalRevenue => '${currencyFormatter.format(_parseDouble(harvestData['total_income']))} đ';
  String get formattedTotalCost => '${currencyFormatter.format(_parseDouble(harvestData['total_cost']))} đ';
  String get formattedNetProfit => '${currencyFormatter.format(_parseDouble(harvestData['profit']))} đ';

  String get compactNetProfit {
    double profit = _parseDouble(harvestData['profit']);
    if (profit >= 1000000) {
      return '${(profit / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} Triệu';
    }
    return currencyFormatter.format(profit);
  }

  double getCostPercentage(String key) {
    double total = _parseDouble(harvestData['total_cost']);
    if (total == 0) return 0.0;
    var breakdown = harvestData['cost_breakdown'] ?? {};
    double cost = _parseDouble(breakdown[key]);
    return cost / total;
  }

  String getFormattedCost(String key) {
    var breakdown = harvestData['cost_breakdown'] ?? {};
    return '${currencyFormatter.format(_parseDouble(breakdown[key]))} đ';
  }
  Future<void> updateHarvestData({required double newYield, required double newPrice, required String newDate}) async {
    if (harvestId == null) return;
    try {
      isLoading.value = true;
      _setupDioHeader();

      final response = await dio.put(
        ApiConstants.updateHarvest(harvestId!),
        data: {
          'crop_season': harvestData['crop_season'],
          'yield_kg': newYield,
          'selling_price': newPrice,
          'actual_harvest_date': newDate,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Thành công', 'Đã cập nhật thông tin thu hoạch!');
        await fetchHarvestDetail();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể cập nhật thu hoạch.');
      print(e.response?.data);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchExpenses() async {
    final seasonId = harvestData['crop_season'];
    if (seasonId == null) return;

    try {
      isExpensesLoading.value = true;
      _setupDioHeader();
      final response = await dio.get('${ApiConstants.getExpenses}?crop_season=$seasonId');
      if (response.statusCode == 200) {
        expenses.value = List<Map<String, dynamic>>.from(response.data);
      }
    } catch (e) {
      print('Lỗi load chi phí: $e');
    } finally {
      isExpensesLoading.value = false;
    }
  }

  Future<void> createExpense(Map<String, dynamic> data) async {
    try {
      _setupDioHeader();
      data['crop_season'] = harvestData['crop_season'];

      final response = await dio.post(ApiConstants.getExpenses, data: data);
      if (response.statusCode == 201) {
        await fetchExpenses();
        await fetchHarvestDetail();
        Get.back();
        Get.snackbar('Thành công', 'Đã thêm chi phí');
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể thêm chi phí');
    }
  }

  Future<void> editExpense(int expenseId, Map<String, dynamic> data) async {
    try {
      _setupDioHeader();
      data['crop_season'] = harvestData['crop_season'];
      final response = await dio.put(ApiConstants.updateExpense(expenseId), data: data);
      if (response.statusCode == 200) {
        await fetchExpenses();
        await fetchHarvestDetail();
        Get.back();
        Get.snackbar('Thành công', 'Đã cập nhật chi phí');
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể sửa chi phí');
    }
  }

  Future<void> removeExpense(int expenseId) async {
    try {
      _setupDioHeader();
      final response = await dio.delete(ApiConstants.deleteExpense(expenseId));
      if (response.statusCode == 204 || response.statusCode == 200) {
        await fetchExpenses();
        await fetchHarvestDetail();
        Get.snackbar('Thành công', 'Đã xóa chi phí');
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể xóa chi phí');
    }
  }
  String getExpenseCategoryName(String category) {
    switch (category) {
      case 'FERTILIZER': return 'Phân bón';
      case 'PESTICIDE': return 'Thuốc trừ sâu';
      case 'SEED': return 'Lúa giống';
      case 'SALARY': return 'Tiền mướn nhân công';
      case 'DRONE': return 'Thuê máy bay';
      case 'OTHER': return 'Chi phí khác';
      default: return 'Chưa phân loại';
    }
  }

  IconData getExpenseIcon(String category) {
    switch (category) {
      case 'FERTILIZER': return Icons.science_outlined;
      case 'PESTICIDE': return Icons.bug_report_outlined;
      case 'SEED': return Icons.eco_outlined;
      case 'SALARY': return Icons.people_outline;
      case 'DRONE': return Icons.flight_takeoff_outlined;
      case 'OTHER': return Icons.more_horiz_outlined;
      default: return Icons.receipt_long;
    }
  }
}