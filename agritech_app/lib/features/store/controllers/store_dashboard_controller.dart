import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class StoreDashboardController extends GetxController {
  var isLoading = true.obs;
  var totalProducts = 0.obs;
  var totalRevenue = 0.obs;
  var bestSellingProducts = <Map<String, dynamic>>[].obs;
  var lowStockAlerts = <Map<String, dynamic>>[].obs;
  final Dio _dio = ApiClient.instance;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      final response = await _dio.get(ApiConstants.getStoreDashboard);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        totalProducts.value = data['total_products'] ?? 0;
        if (data['total_revenue'] != null) {
          totalRevenue.value = (double.tryParse(data['total_revenue'].toString()) ?? 0).toInt();
        } else {
          totalRevenue.value = 0;
        }
        if (data['best_selling_products'] is List) {
          bestSellingProducts.value = List<Map<String, dynamic>>.from(
              data['best_selling_products']
          );
        }
        if (data['low_stock_alerts'] is List) {
          lowStockAlerts.value = List<Map<String, dynamic>>.from(
              data['low_stock_alerts']
          );
        }
      }
      print('Dashboard tải thành công: $response');
    } on DioException catch (e) {
      print('Dio Error tải Dashboard: ${e.message}');
      Get.snackbar(
        'Lỗi kết nối',
        'Không thể kết nối đến máy chủ. Vui lòng thử lại.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Lỗi tải Dashboard: $e');
      Get.snackbar(
        'Lỗi dữ liệu',
        'Không thể tải dữ liệu tổng quan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}