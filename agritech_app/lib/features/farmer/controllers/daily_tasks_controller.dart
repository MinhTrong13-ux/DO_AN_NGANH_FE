import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/utils.dart';

class DailyTasksController extends GetxController {
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var selectedFilter = 'Tất cả'.obs;
  var allTasks = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get todayTasks {
    final todayStr = AppUtils.formatDate(DateTime.now(), pattern: 'yyyy-MM-dd');
    return allTasks.where((t) => t['work_date'] == todayStr).toList();
  }
  List<Map<String, dynamic>> get otherTasks {
    final todayStr = AppUtils.formatDate(DateTime.now(), pattern: 'yyyy-MM-dd');
    return allTasks.where((t) => t['work_date'] != todayStr).toList();
  }
  Map<String, dynamic> currentCrop = {};

  int? cropSeasonId;
  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    if (Get.arguments != null && Get.arguments['crop_id'] != null) {
      cropSeasonId = Get.arguments['crop_id'];
      currentCrop = Get.arguments['crop'] ?? {};
    }
    fetchTasks();
    ever(selectedFilter, (_) => fetchTasks());
    debounce(searchQuery, (_) => fetchTasks(), time: const Duration(milliseconds: 500));
  }

  void _setupDioHeader() {
    final token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> fetchTasks() async {
    _setupDioHeader();
    isLoading.value = true;
    try {
      String url = ApiConstants.getDailyTasks;
      List<String> queryParams = [];

      if (cropSeasonId != null) {
        queryParams.add('crop_season_id=$cropSeasonId');
      }
      if (searchQuery.value.trim().isNotEmpty) {
        queryParams.add('search=${searchQuery.value.trim()}');
      }
      if (selectedFilter.value == 'Đang làm') {
        queryParams.add('status=PENDING');
      } else if (selectedFilter.value == 'Hoàn thành') {
        queryParams.add('status=COMPLETED');
      }
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await dio.get(url);
      if (response.statusCode == 200) {
        allTasks.assignAll(List<Map<String, dynamic>>.from(response.data));
      }
    } catch (e) {
      print('Lỗi tải công việc: $e');
    } finally {
      isLoading.value = false;
    }
  }
}