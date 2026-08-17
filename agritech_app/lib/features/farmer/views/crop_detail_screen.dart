import 'package:agritech_app/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/crop_detail_controller.dart';
import '../../../core/utils.dart';
import 'add_expense_bottom_sheet.dart';

class CropDetailScreen extends StatelessWidget {
  final controller = Get.put(CropDetailController());

  CropDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Obx(() => Text(
            'Danh sách mùa vụ -\n${controller.currentField['field_name'] ?? 'Chi tiết ruộng'}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
            maxLines: 2)),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => _buildFieldInfoCard()),
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Icon(Icons.eco_outlined, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Đang canh tác', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Obx(() => _buildOngoingCropSection()),
                const SizedBox(height: 24),

                _buildSearchBar(),

                const SizedBox(height: 24),
                const Row(
                  children: [
                    Icon(Icons.history, color: Colors.orangeAccent),
                    SizedBox(width: 8),
                    Text('Lịch sử mùa vụ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Obx(() => _buildHistorysSection()),
              ],
            ),
          ),
          Obx(() {
            if (controller.isLoading.value) {
              return Container(
                color: Colors.white.withValues(alpha: 0.5),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: controller.goToCreateCrop,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Đăng ký mùa vụ mới',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green[800],
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldInfoCard() {
    final field = controller.currentField;
    final imageUrl = field['image'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: (imageUrl != null && imageUrl.toString().isNotEmpty)
                ? Image.network(imageUrl, width: 120, height: 120, fit: BoxFit.cover)
                : Container(
              width: 80,
              height: 80,
              color: Colors.green[50],
              child: Icon(Icons.landscape, color: Colors.green[300]),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            field['field_name'] ?? 'Không có tên',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildInfoChip(Icons.straighten, 'Diện tích', controller.getFormattedArea()),
              _buildInfoChip(Icons.map_outlined, 'Địa điểm', field['address_detail'] ?? 'Không có địa điểm'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: (value) => controller.searchQuery.value = value,
            decoration: InputDecoration(
              hintText: 'Tìm theo tên giống, ngày sạ...',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.green[600]!),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.green[700],
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              FocusScope.of(Get.context!).unfocus();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: Colors.brown[600]),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildOngoingCropSection() {
    final crop = controller.ongoingCrop.value;

    if (crop == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: const Text(
          'Chưa có mùa vụ nào đang canh tác.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final varietyName = controller.getVarietyName(crop);
    final cropName = controller.getCropName(crop);

    final sowDateFormatted = AppUtils.formatDate(crop['sowing_days']);
    final harvestDateFormatted = AppUtils.formatDate(crop['expected_harvest']);

    final progress = controller.calculateProgress(crop['sowing_days'], crop['expected_harvest']);
    final currentCost = controller.getCurrentCost(crop);

    int riceAgeDays = 0;
    if (crop['sowing_days'] != null) {
      final sowDate = DateTime.tryParse(crop['sowing_days'].toString());
      if (sowDate != null) {
        final diff = DateTime.now().difference(sowDate).inDays;
        riceAgeDays = diff < 0 ? 0 : diff;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => controller.goToTaskList(crop['id'], crop),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.green[50],
                      child: Icon(Icons.grass, color: Colors.green[700]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cropName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Giống: $varietyName', style: TextStyle(fontSize: 14, color: Colors.black)),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                        onSelected: (value) {
                          if (value == 'edit') {
                            controller.editCrop(crop);
                          }
                          if (value == 'delete') {
                            final cropId = crop['id'] is int
                                ? crop['id']
                                : int.tryParse(crop['id']?.toString() ?? '');

                            if (cropId != null) {
                              controller.deleteCrop(cropId);
                            } else {
                              Get.snackbar('Lỗi', 'Không tìm thấy ID mùa vụ');
                            }
                          }
                          if (value == 'works') {
                            controller.goToTaskList(crop['id'], crop);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 20, color: Colors.blue),
                                SizedBox(width: 8),
                                Text('Chỉnh sửa'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 20, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Xóa', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'works',
                            child: Row(
                              children: [
                                Icon(Icons.work, size: 20, color: Colors.blue),
                                SizedBox(width: 8),
                                Text('Công việc'),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDataCol('Ngày gieo sạ', sowDateFormatted),
                    _buildDataCol('Dự kiến thu hoạch', harvestDateFormatted),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chi phí hiện tại', style: TextStyle(fontSize: 14, color: Colors.black)),
                        const SizedBox(height: 4),
                        Text(
                          currentCost,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Get.bottomSheet(
                          AddExpenseBottomSheet(
                            isLoading: controller.isAddingExpense,
                            onSubmit: (categoryCode, amount, note) {
                              controller.addExpense(
                                categoryCode: categoryCode,
                                amount: amount,
                                note: note,
                              );
                            },
                          ),
                          isScrollControlled: true,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.green[200]!),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 16, color: Colors.green[700]),
                            const SizedBox(width: 4),
                            Text(
                              'Thêm chi phí',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('Tiến độ mùa vụ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green[200]!),
                          ),
                          child: Text(
                            '$riceAgeDays ngày tuổi',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  color: Colors.green[700],
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showHarvestDialog(crop),
                    icon: const Icon(Icons.agriculture, color: Colors.white),
                    label: const Text(
                      'Thu hoạch mùa vụ này',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[700],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorysSection() {
    if (controller.historyCrops.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: const Text('Chưa có dữ liệu lịch sử mùa vụ.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }

    return Column(
      children: [
        ...controller.historyCrops.map((crop) => _buildHistoryCard(crop)).toList(),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> crop) {
    final sowDate = AppUtils.formatDate(crop['sowing_days']);
    final harvestDate = AppUtils.formatDate(crop['expected_harvest']);
    final cropName = controller.getCropName(crop);
    final yieldText = controller.getYield(crop);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            final harvestData = crop['harvest'];
            if (harvestData != null && harvestData['id'] != null) {
              final harvestId = harvestData['id'];
              Get.toNamed(AppRoutes.harvestDetail, arguments: {'harvest_id': harvestId});
            } else {
              Get.snackbar(
                'Thông báo',
                'Mùa vụ này chưa có chi tiết thu hoạch.',
                backgroundColor: Colors.orange[600],
                colorText: Colors.white,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(cropName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => controller.deleteCrop(crop['id']),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                  minimumSize: const Size(0, 32),
                                  backgroundColor: Colors.red[50],
                                  elevation: 0,
                                ),
                                child: Text('Xóa', style: TextStyle(color: Colors.red[700])),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Giống: ${controller.getVarietyName(crop)} ($sowDate - $harvestDate)',
                            style: const TextStyle(fontSize: 14, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Năng suất', style: TextStyle(fontSize: 12)),
                          Text(yieldText, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700], fontSize: 14)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),
                        child: const Row(
                          children: [
                            Icon(Icons.check, size: 14, color: Colors.black54),
                            SizedBox(width: 4),
                            Text('Đã thu hoạch', style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataCol(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
  void _showHarvestDialog(Map<String, dynamic> crop) {
    final quantityController = TextEditingController();
    final priceController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    Get.dialog(
      StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Thông tin thu hoạch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(primary: Colors.green[700]!),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (pickedDate != null) {
                        setState(() => selectedDate = pickedDate);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ngày: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          Icon(Icons.calendar_today, color: Colors.green[700], size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: quantityController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Khối lượng (Tấn)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Giá bán (đ/kg)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Hủy', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (quantityController.text.isEmpty || priceController.text.isEmpty) {
                      Get.snackbar('Lỗi', 'Vui lòng nhập đầy đủ thông tin');
                      return;
                    }
                    String formattedDate = AppUtils.formatDate(selectedDate,pattern: 'yyyy-MM-dd');

                    controller.harvestCrop(
                      cropId: crop['id'],
                      quantity: quantityController.text,
                      price: priceController.text,
                      harvestDate: formattedDate,
                    );
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: const Text('Xác nhận', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
      ),
    );
  }
}