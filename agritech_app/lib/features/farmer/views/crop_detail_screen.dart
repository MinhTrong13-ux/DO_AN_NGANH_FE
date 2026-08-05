import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../features/auth/controllers/Crop_controller.dart';

class CropDetailScreen extends StatelessWidget{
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
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
          maxLines: 2
      )
      ),
        actions: [
          //TextBox()
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx((){
        if(controller.isLoading.value){
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldInfoCard(),
              const SizedBox(height: 24),

              Row(
                children: [
                  Icon(Icons.eco_outlined,color: Colors.green,),
                  const SizedBox(width: 8),
                  const Text('Đang canh tác', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              _buildOngoingCropSection(),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.history,color: Colors.orangeAccent),
                  const SizedBox(width: 8),
                  const Text('Lịch sử mùa vụ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              _buildHistorysSection(),
            ],
          ),
        );
      }),
      bottomNavigationBar: Container(
      padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),blurRadius: 10,offset: const Offset(0, -5))
        ],
        ),
          child: ElevatedButton.icon(
              onPressed: controller.goToCreateCrop,
              label: const Text('Đăng ký mùa vụ mới', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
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
            child: (imageUrl != null && imageUrl
                .toString()
                .isNotEmpty)
                ? Image.network(
                imageUrl, width: 80, height: 80, fit: BoxFit.cover)
                : Container(width: 80,
                height: 80,
                color: Colors.green[50],
                child: Icon(Icons.landscape, color: Colors.green[300])),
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
              _buildInfoChip(
                  Icons.straighten, 'Diện tích', controller.getFormattedArea()),
              _buildInfoChip(Icons.map_outlined, 'Địa điểm',
                  field['address_detail'] ?? 'Không có địa điểm'),
            ],
          ),
        ],
      ),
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
        child: const Text('Chưa có mùa vụ nào đang canh tác.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }

    final varietyName = controller.getVarietyName(crop);
    final cropName = controller.getCropName(crop);
    final sowDate = crop['sowing_days'] ?? '--/--/----';
    final harvestDate = crop['expected_harvest'] ?? '--/--/----';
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
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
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
              _buildDataCol('Ngày gieo sạ', sowDate),
              _buildDataCol('Dự kiến thu hoạch', harvestDate),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDataCol('Giai đoạn', currentStage),
              _buildDataCol('Chi phí hiện tại', currentCost),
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
        child: const Text('Chưa có dữ liệu lịch sử mùa vụ.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }

    return Column(
      children: [
        ...controller.historyCrops.map((crop) => _buildHistoryCard(crop)).toList(),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () {},
          icon: const Text('Xem toàn bộ lịch sử', style: TextStyle(color: Colors.green)),
          label: const Icon(Icons.keyboard_arrow_down, color: Colors.green),
        )
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> crop) {
    final sowDate = crop['sowing_days'] ?? '';
    final harvestDate = crop['expected_harvest'] ?? '';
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