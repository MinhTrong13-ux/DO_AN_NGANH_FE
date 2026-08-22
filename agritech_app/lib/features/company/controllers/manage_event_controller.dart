import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class ManageEventController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var isLoading = false.obs;
  var totalEvents = 0.obs;
  var totalParticipants = 0.obs;
  var topEvent = <String, dynamic>{}.obs;
  var rawChartData = <Map<String, dynamic>>[].obs;
  var normalizedChartData = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchEventDashboard();
  }

  Future<void> fetchEventDashboard() async {
    try {
      isLoading.value = true;
      final response = await _dio.get(ApiConstants.getEventDashboard);
      if (response.statusCode == 200) {
        final data = response.data;
        totalEvents.value = data['total_events'];
        totalParticipants.value = data['total_participants'];
        topEvent.value = data['top_event'] != null ? Map<String, dynamic>.from(data['top_event']) : {};
        List<dynamic> chartList = data['chart_data'] ?? [];
        double maxCount = 0;
        for (var item in chartList) {
          double count = (item['value'] ?? 0).toDouble();
          if (count > maxCount) {
            maxCount = count;
          }
        }
        normalizedChartData.value = chartList.map((item) {
          double count = (item['value'] ?? 0).toDouble();
          double normalizedCount = maxCount == 0 ? 0.0 : (count / maxCount);
          return {
            'label': item['label'],
            'value': normalizedCount,
            'real_value': count,
          };
        }).toList();
      }
    } catch (e) {
      print("Lỗi tải dashboard: $e");
      Get.snackbar('Lỗi', 'Không thể tải dữ liệu thống kê');
    } finally {
      isLoading.value = false;
    }
  }
}
