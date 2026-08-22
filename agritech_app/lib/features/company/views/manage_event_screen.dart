import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/manage_event_controller.dart';

class ManageEventScreen extends StatelessWidget {
  ManageEventScreen({super.key});
  final ManageEventController controller = Get.put(ManageEventController());
  final Color primaryGreen = const Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text('Quản lý sự kiện', style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tổng quan về các hoạt động sự kiện nông nghiệp.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 24),

              _buildStatCard(
                icon: Icons.calendar_month,
                iconColor: Colors.green[700]!,
                title: 'Tổng số sự kiện',
                value: controller.totalEvents.value.toString(),
                trend: 'Đang hoạt động',
                isPositive: true,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                icon: Icons.people_alt,
                iconColor: Colors.brown[600]!,
                title: 'Tổng số người tham gia',
                value: controller.totalParticipants.value.toString(),
                trend: 'Tổng cộng',
                isPositive: true,
              ),
              const SizedBox(height: 32),

              if (controller.topEvent.isNotEmpty) ...[
                const Text('Sự kiện nổi bật', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 16),
                _buildFeaturedEventCard(),
                const SizedBox(height: 32),
              ],

              const Text('Thống kê sự kiện', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 16),
              _buildChartSection(),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }
  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String trend,
    required bool isPositive,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: iconColor.withOpacity(0.1),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Text(title, style: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? Colors.green[600] : Colors.red, size: 16),
              const SizedBox(width: 4),
              Text(trend, style: TextStyle(color: isPositive ? Colors.green[700] : Colors.red, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFeaturedEventCard() {
    final event = controller.topEvent;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            (event['image'] as String?) ?? 'https://images.unsplash.com/photo-1595009695449-651ee197b1b5?auto=format&fit=crop&q=80',            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 160, color: Colors.grey[300], child: const Icon(Icons.image, size: 50, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green[600], borderRadius: BorderRadius.circular(20)),
                  child: const Text('Phổ biến nhất', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                Text(
                  event['title'] ?? 'Chưa có dữ liệu',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.people, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text('${event['participant_count'] ?? 0} người tham gia', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildChartSection() {
    final chartData = controller.normalizedChartData;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Người tham gia', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('6 tháng qua', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: Colors.green[700]),
                        const SizedBox(width: 4),
                        Text('Tổng số', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 180,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: chartData.map((data) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${(data['real_value'] as num).toInt()}',
                          style: TextStyle(
                              color: Colors.green[800],
                              fontSize: 10,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 35,
                          height: 120 * (data['value'] as double),
                          decoration: BoxDecoration(
                            color: Colors.green[700],
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(data['label'], style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w500)),
                      ],
                    );
                  }).toList(),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}