import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/Crop_controller.dart';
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
          // 🌟 Thêm dòng icon này vào:
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Đăng ký mùa vụ mới',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold
            ),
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
        child: const Text('Chưa có mùa vụ nào đang canh tác.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }

    final varietyName = controller.getVarietyName(crop);
    final cropName = controller.getCropName(crop);

    final sowDateFormatted = formatDate(crop['sowing_days']);
    final harvestDateFormatted = formatDate(crop['expected_harvest']);

    final progress = controller.calculateProgress(crop['sowing_days'], crop['expected_harvest']);

    final currentStage = controller.getCurrentStage(crop);
    final currentCost = controller.getCurrentCost(crop);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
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
                    Text('Giống: $varietyName', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: crop['status'] == 'PREPARE' ? Colors.orange[700] : Colors.green[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.autorenew, color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      crop['status'] == 'PREPARE' ? 'Chuẩn bị' : 'Đang phát triển',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Công việc mùa vụ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => showTaskListBottomSheet(crop),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.assignment_outlined, size: 16, color: Colors.blue[700]),
                          const SizedBox(width: 4),
                          Text(
                            'Danh sách (${(crop['tasks'] as List? ?? []).where((t) => t['status'] == 'COMPLETED').length}/${(crop['tasks'] as List? ?? []).length})',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.chevron_right, size: 16, color: Colors.blue[700]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Chi phí hiện tại',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentCost,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                  const SizedBox(height: 8),

                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      Get.bottomSheet(
                        const AddExpenseBottomSheet(),
                        isScrollControlled: true,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                            'Thêm',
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiến độ mùa vụ', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
        ],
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
    final sowDate = formatDate(crop['sowing_days']);
    final harvestDate = formatDate(crop['expected_harvest']);
    final cropName = controller.getCropName(crop);
    final yieldText = controller.getYield(crop);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: Colors.grey[200], child: Icon(Icons.agriculture, color: Colors.grey[700])),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cropName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('$sowDate - $harvestDate', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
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


}