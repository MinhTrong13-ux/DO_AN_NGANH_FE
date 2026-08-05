import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';

class CropDetailController extends GetxController {
  var currentField = <String, dynamic>{}.obs;
  var ongoingCrop = Rxn<Map<String, dynamic>>();
  var historyCrops = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    _initFieldData();
  }

  void _setupDioHeader() {
    final token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  void _initFieldData() {
    final args = Get.arguments;
    if (args is Map) {
      currentField.value = Map<String, dynamic>.from(args['field'] ?? args);
      if (currentField['id'] != null) {
        fetchCropSeasons(currentField['id']);
      }
    }
  }

  Future<void> fetchCropSeasons(int fieldId) async {
    isLoading.value = true;
    try {
      final response = await dio.get('${ApiConstants.getCrops}?field_id=$fieldId');

      if (response.statusCode == 200) {
        final List rawData = response.data is Map ? (response.data['results'] ?? []) : response.data;
        final data = List<Map<String, dynamic>>.from(rawData);

        final active = data.where((c) => c['status'] == 'ONGOING' || c['status'] == 'PREPARE').toList();
        final completed = data.where((c) => c['status'] == 'COMPLETED').toList();

        ongoingCrop.value = active.isNotEmpty ? active.first : null;
        historyCrops.assignAll(completed);
      }
    } catch (e) {
      print('Lỗi tải danh sách mùa vụ của ruộng: $e');
    } finally {
      isLoading.value = false;
    }
  }


  String getFormattedArea() {
    final area = currentField['area'] ?? 0;
    final unitKey = currentField['unit']?.toString().toUpperCase() ?? '';

    switch (unitKey) {
      case 'BIG': return '$area Công (Lớn)';
      case 'SMALL': return '$area Công (Nhỏ)';
      case 'HECTA': return '$area Hecta';
      default: return '$area $unitKey';
    }
  }

  String getVarietyName(Map<String, dynamic>? crop) {
    if (crop == null || crop['rice_variety'] == null) return 'Chưa cập nhật';
    return crop['rice_variety']['name']?.toString() ?? 'Chưa cập nhật';
  }

  String getYield(Map<String, dynamic>? crop) {
    if (crop == null || crop['harvest'] == null) return '--';

    final yieldKg = double.tryParse(crop['harvest']['yield_kg']?.toString() ?? '0') ?? 0.0;
    return '${(yieldKg / 1000).toStringAsFixed(1)} Tấn';
  }

  double calculateProgress(String? sowDate, String? harvestDate) {
    if (sowDate == null || harvestDate == null) return 0.0;
    try {
      final start = DateTime.parse(sowDate);
      final end = DateTime.parse(harvestDate);
      final now = DateTime.now();

      if (now.isBefore(start)) return 0.0;
      if (now.isAfter(end)) return 1.0;

      final totalDays = end.difference(start).inDays;
      if (totalDays <= 0) return 0.0;

      return (now.difference(start).inDays / totalDays).clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  String getCurrentCost(Map<String, dynamic>? crop) {
    if (crop == null) return '0 VNĐ';

    double cost = 0.0;
    if (crop['status'] == 'COMPLETED' && crop['harvest'] != null) {
      cost = double.tryParse(crop['harvest']['total_cost']?.toString() ?? '0') ?? 0.0;
    } else {
      cost = double.tryParse(crop['total_expenses']?.toString() ?? '0') ?? 0.0;
    }
    return _formatCurrency(cost);
  }

  String _formatCurrency(double amount) {
    if (amount <= 0) return '0 VNĐ';
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M VNĐ';
    return '${amount.toInt()} VNĐ';
  }

  String getCurrentStage(Map<String, dynamic>? crop) {
    if (crop == null) return 'Đang phát triển';

    final List tasks = crop['tasks'] ?? [];
    if (tasks.isEmpty) return 'Đang phát triển';

    final pendingTask = tasks.firstWhere(
          (task) => task['status'] == 'PENDING',
      orElse: () => null,
    );

    if (pendingTask != null) {
      return pendingTask['standard_process']?['title']?.toString() ?? 'Đang canh tác';
    }

    if (tasks.every((task) => task['status'] == 'COMPLETED')) {
      return 'Chờ thu hoạch';
    }

    return 'Đang phát triển';
  }

  String getCropName(Map<String, dynamic>? crop) {
    if (crop == null) return 'Lúa vụ mới';

    final sowDate = crop['sowing_days']?.toString() ?? '';
    final year = sowDate.length >= 4 ? sowDate.substring(0, 4) : DateTime.now().year.toString();
    return 'Lúa vụ $year';
  }

  void goToCreateCrop() {
    Get.toNamed('/create-crop', arguments: {'field': currentField})?.then((_) {
      if (currentField['id'] != null) {
        fetchCropSeasons(currentField['id']);
      }
    });
  }
}