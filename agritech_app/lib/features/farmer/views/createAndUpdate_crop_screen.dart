import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/createAndUpdate_crop_controller.dart';

class CreateCropScreen extends StatelessWidget {
  final controller = Get.put(CreateCropController());
  CreateCropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Obx(() => Text(
          controller.isEditMode.value ? 'Cập nhật mùa vụ' : 'Đăng ký mùa vụ mới',
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
        )),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ruộng canh tác', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.landscape, color: Colors.green[700], size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          controller.fieldData['field_name'] ?? 'Không rõ tên ruộng',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green[900]),
                        ),
                      ),
                      const Icon(Icons.check_circle, color: Colors.green),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Giống lúa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Obx(() {
                  if (controller.isFetchingVarieties.value) {
                    return const Center(child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(color: Colors.green),
                    ));
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        hint: const Text('Chọn giống lúa sẽ gieo trồng'),
                        value: controller.selectedVarietyId.value,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.green),
                        items: controller.riceVarieties.map((variety) {
                          return DropdownMenuItem<int>(
                            value: variety['id'],
                            child: Text(variety['name']),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedVarietyId.value = val;
                        },
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),

                const Text('Ngày gieo sạ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => controller.pickSowingDate(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Obx(() {
                          final date = controller.selectedDate.value;
                          final dateStr = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
                          return Text(
                            dateStr,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          );
                        }),
                        const Icon(Icons.calendar_month, color: Colors.green),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Obx(() => Text(
                        controller.isEditMode.value
                            ? 'Nếu bạn đổi ngày gieo sạ hoặc giống lúa, lịch chăm sóc hiện tại có thể sẽ được tính toán lại.'
                            : 'Hệ thống sẽ tự động lên lịch các công việc chăm sóc (bón phân, xịt thuốc) dựa trên ngày gieo sạ này.',
                        style: TextStyle(fontSize: 13, color: Colors.orange[800], fontStyle: FontStyle.italic),
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Obx(() {
            if (controller.isLoading.value) {
              return Container(
                color: Colors.white.withValues(alpha: 0.6),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.green),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))
          ],
        ),
        child: Obx(() => ElevatedButton(
          onPressed: controller.submitCrop,
          style: ElevatedButton.styleFrom(
            backgroundColor: controller.isEditMode.value ? Colors.blue[700] : Colors.green[700],
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            controller.isEditMode.value ? 'CẬP NHẬT MÙA VỤ' : 'LƯU & TẠO LỊCH CHĂM SÓC',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        )),
      ),
    );
  }
}