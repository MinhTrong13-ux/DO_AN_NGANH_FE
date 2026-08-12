import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';

class CreateCropController extends GetxController {
  var isLoading = false.obs;
  var isFetchingVarieties = false.obs;
  final accessToken = LocalStorage.getAccessToken();
  var selectedDate = DateTime.now().obs;
  var selectedVarietyId = Rxn<int>();

  late Map<String, dynamic> fieldData;

  var riceVarieties = <Map<String, dynamic>>[].obs;

  final dio = Dio();

  @override
  void onInit() {
    super.onInit();
    fieldData = Get.arguments['field'] ?? {};
    fetchRiceVarieties();
  }

  Future<void> pickSowingDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('vi', 'VN'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green[700]!,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
    }
  }

Future<void> fetchRiceVarieties() async {

  isFetchingVarieties.value = true;
  try {
    final response = await dio.get(
      ApiConstants.getRiceVarieties,
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      ),
    );
    if (response.statusCode == 200) {

      riceVarieties.value = List<Map<String, dynamic>>.from(
      (response.data as List).map((item) => Map<String, dynamic>.from(item))
  );
}
} catch (e) {
  print('Lỗi fetchRiceVarieties: $e');

  Get.snackbar(
    'Lỗi',
    'Không thể tải danh sách giống lúa',
    backgroundColor: Colors.red[600],
    colorText: Colors.white,
  );
} finally {
  isFetchingVarieties.value = false;
}
}

  String getFormattedDateForApi(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> submitCreateCrop() async {
    if (selectedVarietyId.value == null) {
      Get.snackbar('Thông báo', 'Vui lòng chọn giống lúa!',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final sowingDaysStr = getFormattedDateForApi(selectedDate.value);
      final fieldId = fieldData['id'];

      final response = await dio.post(ApiConstants.createCrop, data: {
        'field': fieldId,
        'rice_variety': selectedVarietyId.value,
        'sowing_days': sowingDaysStr,
      },options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
        })
      );
      if(response.statusCode == 201)
        {
          final newCropId = response.data['id'];
          if(newCropId != null)
            {
              await dio.post(ApiConstants.generateTasks(newCropId), options: Options(
                headers: {
                  'Authorization': 'Bearer $accessToken',
                })
              );
            }
        }
      Get.back(result: true);

      Get.snackbar(
        'Thành công',
        'Đã đăng ký mùa vụ và tự động tạo lịch chăm sóc!',
        backgroundColor: Colors.green[600],
        colorText: Colors.white,
      );

    } catch (e) {
      Get.snackbar('Lỗi', 'Bạn chỉ được tạo mùa vụ mới khi đã thu hoạch mùa vụ này!',
          backgroundColor: Colors.red[600], colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}