import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart'; // Yêu cầu package: intl
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';
import 'crop_detail_controller.dart';
import 'daily_tasks_controller.dart';

class TaskDetailController extends GetxController {
  var task = <String, dynamic>{}.obs;
  var isLoading = false.obs;
  var isCompleting = false.obs;
  var isAddingExpense = false.obs;
  final accessToken = LocalStorage.getAccessToken();
  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _initTaskData();
  }

  void _initTaskData() {
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic>) {
      task.value = Map<String, dynamic>.from(args);
    }
  }

  Future<void> completeTask() async {
    final taskId = task['id'];
    if (taskId == null) {
      Get.snackbar('Lỗi', 'Không tìm thấy ID công việc!');
      return;
    }

    isCompleting.value = true;
    try {
      final updateUrl = ApiConstants.updateTask(taskId);
      final response = await dio.patch(
        updateUrl,
        data: {'status': 'COMPLETED'},
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      if (response.statusCode == 200) {
        task['status'] = 'COMPLETED';
        Get.back();
        if (Get.isRegistered<DailyTasksController>()) {
          Get.find<DailyTasksController>().fetchTasks();
        }
        Get.snackbar(
          'Thành công',
          'Đã hoàn thành công việc!',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }

    } on DioException catch (e) {
      print('Lỗi completeTask: ${e.response?.data}');
      Get.snackbar(
        'Lỗi',
        'Không thể cập nhật trạng thái công việc. Vui lòng thử lại!',
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print('Lỗi hệ thống: $e');
    } finally {
      isCompleting.value = false;
    }
  }

  Future<void> addExpense({
    int? cropId,
    int? taskId,
    required String categoryCode,
    required double amount,
    required String note,
  }) async {
    final targetCropId = cropId ?? task['crop_season'] ?? task['crop_id'];
    if (targetCropId == null) {
      Get.snackbar(
        'Lỗi',
        'Không tìm thấy thông tin mùa vụ để gán chi phí!',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isAddingExpense.value = true;
    try {
      final Map<String, dynamic> bodyData = {
        'crop_season': targetCropId,
        'category': categoryCode,
        'amount': amount,
        'note': note,
      };
      final targetTaskId = taskId ?? task['id'];
      if (targetTaskId != null) {
        bodyData['daily_task'] = targetTaskId;
      }

      final response = await dio.post(
        ApiConstants.createExpense,
        data: bodyData,
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
      if (response.statusCode == 201) {
        Get.back();
        if (Get.isRegistered<CropDetailController>()) {
          Get.find<CropDetailController>().fetchCropSeasons();
        }
        Get.snackbar(
          'Thành công',
          'Đã ghi nhận chi phí mới',
          backgroundColor: Colors.green[600],
          colorText: Colors.white,
        );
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

  void showAddExpenseBottomSheet(BuildContext context) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String selectedCategory = 'FERTILIZER';

    final Map<String, String> categories = {
      'FERTILIZER': 'Phân bón',
      'PESTICIDE': 'Thuốc bảo vệ thực vật',
      'LABOR': 'Nhân công',
      'SEED': 'Giống',
      'OTHER': 'Chi phí khác',
    };

    Get.bottomSheet(
      Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Thêm chi phí phát sinh', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),

                const Text('Danh mục chi phí', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: categories.entries.map((entry) => DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                  )).toList(),
                  onChanged: (val) { if (val != null) selectedCategory = val; },
                ),
                const SizedBox(height: 16),

                const Text('Số tiền (VNĐ)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    CurrencyInputFormatter(),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: 500,000',
                    suffixText: 'VNĐ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Ghi chú', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Nhập nội dung ghi chú (nếu có)...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 24),

                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isAddingExpense.value
                        ? null
                        : () {
                      final amountText = amountController.text.replaceAll(',', '');
                      final amount = double.tryParse(amountText.trim());

                      if (amount == null || amount <= 0) {
                        Get.snackbar('Thông báo', 'Vui lòng nhập số tiền hợp lệ!',
                            backgroundColor: Colors.orange, colorText: Colors.white);
                        return;
                      }
                      addExpense(
                        categoryCode: selectedCategory,
                        amount: amount,
                        note: noteController.text.trim(),
                      );
                    },
                    child: isAddingExpense.value
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('LƯU CHI PHÍ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    String numericString = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (numericString.isEmpty) return newValue;
    int value = int.parse(numericString);
    final formatter = NumberFormat('#,###', 'en_US');
    String newText = formatter.format(value);
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}