import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/local_storage.dart';

class CropDetailController extends GetxController {
  var currentField = <String, dynamic>{}.obs;
  var ongoingCrop = Rxn<Map<String, dynamic>>();
  var historyCrops = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  final isAddingExpense = false.obs;

  final expenseCategories = {
    'FERTILIZER': 'Phân bón',
    'PESTICIDE': 'Thuốc trừ sâu',
    'SEED': 'Lúa giống',
    'SALARY': 'Tiền mướn nhân công',
    'DRONE': 'Thuê máy bay',
    'OTHER': 'Chi phí khác',
  };


  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    _initFieldData();
    debounce(
      searchQuery,
          (String query) => fetchCropSeasons(keyword: query),
      time: const Duration(milliseconds: 500),
    );

  }
  Future<void> addExpense({required String categoryCode,required double amount,required String note}) async {
    final crop = ongoingCrop.value;
    if (crop == null) return;
    isAddingExpense.value = true;
    try{
      final response = await dio.post(
        ApiConstants.createExpense,
        data: {
          'crop_season': crop['id'],
          'category': categoryCode,
          'amount': amount,
          'note': note,
        },
      );
      if(response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          'Thành công',
          'Đã ghi nhận chi phí mới',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
        );

        await fetchCropSeasons(fieldId: crop['field_id']);
      }
    } catch (e) {
      print('Lỗi khi thêm chi phí: $e');
      Get.snackbar(
        'Lỗi',
        'Không thể thêm chi phí, vui lòng thử lại!',
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
      );
    } finally {
      isAddingExpense.value = false;
    }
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
        fetchCropSeasons(fieldId: currentField['id']);
      }
    }
  }

  Future<void> fetchCropSeasons({int? fieldId,String? keyword}) async {
    final id = fieldId ?? currentField['id'];
    if (id == null) return;
    final searchStr = keyword ?? searchQuery.value;
    if(searchStr.isEmpty) {
      isLoading.value = true;
    }
    try {
      String url = '${ApiConstants.getCrops}?field_id=$id';
      if (searchStr.isNotEmpty) {
        url += '&search=$searchStr';
      }
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final List rawData = response.data;
        final data = List<Map<String, dynamic>>.from(rawData);
        if(searchStr.isEmpty) {
          final active = data.where((c) =>
          c['status'] == 'ONGOING' || c['status'] == 'PREPARE').toList();
          ongoingCrop.value = active.isNotEmpty ? active.first : null;
        }
        final completed = data.where((c) => c['status'] == 'COMPLETED').toList();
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
      case 'BIG': return '$area Công Tầm Lớn';
      case 'SMALL': return '$area Công Tầm Nhỏ';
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
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)} Triệu VNĐ';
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
    Get.toNamed(AppRoutes.createCrop, arguments: {'field': currentField})?.then((result) {
      if (result == true && currentField['id'] != null) {
        fetchCropSeasons(fieldId: currentField['id']);
      }
    });
  }
  void goToTaskList(int Crop)
  {
    Get.toNamed(AppRoutes.createCrop, arguments: {'field': currentField})?.then((result) {
      if (result == true && currentField['id'] != null) {
        fetchCropSeasons(fieldId: currentField['id']);
      }
    });
  }
  void deleteCrop(int id) {
    Get.defaultDialog(
      title: 'Xác nhận xóa',
      middleText: 'Bạn có chắc chắn muốn xóa mùa vụ này không?',
      textConfirm: 'Xóa',
      textCancel: 'Hủy',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        try {
          _setupDioHeader();
          final response = await dio.delete(ApiConstants.deleteCrop(id));
          if (response.statusCode == 200 || response.statusCode == 204) {
            if (ongoingCrop.value != null && ongoingCrop.value!['id'] == id) {
              ongoingCrop.value = null;
            }
            historyCrops.removeWhere((item) => item['id'] == id);
            Get.snackbar('Thành công', 'Đã xóa mùa vụ khỏi hệ thống',
                backgroundColor: Colors.green, colorText: Colors.white);
          }
        } on DioException catch (e) {
          Get.snackbar('Lỗi', 'Không thể xóa mùa vụ này',
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      },
    );
  }
}