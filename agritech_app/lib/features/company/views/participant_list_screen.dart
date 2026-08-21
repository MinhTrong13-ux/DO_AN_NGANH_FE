import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/participant_list_controller.dart';

class ParticipantListScreen extends StatelessWidget {
  ParticipantListScreen({super.key});

  final ParticipantListController controller = Get.put(ParticipantListController());
  final Color primaryGreen = const Color(0xFF1B5E20);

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
        title: Text('Chi tiết sự kiện', style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEventSummaryCard(),
            const SizedBox(height: 24),
            const Text(
              'Danh sách Nông dân tham gia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            _buildActionTools(),
            const SizedBox(height: 16),
            _buildParticipantsList(),
            const SizedBox(height: 16),
            _buildPagination(),
          ],
        ),
      ),
    );
  }

  Widget _buildEventSummaryCard() {
    return Obx(() {
      final event = controller.eventData;
      if (event.isEmpty) return const SizedBox();
      return Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: Colors.green[600]),
                      const SizedBox(width: 4),
                      Text(
                        event['status'] ?? 'Đang diễn ra',
                        style: TextStyle(color: Colors.green[700], fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Text('Sự kiện thứ:${event['id'] ?? 'XXXX'}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                event['image_url'] ?? '',
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              event['title'] ?? 'Tên sự kiện',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.3),
            ),
            const SizedBox(height: 8),
            Text(
              event['content'] ?? 'Mô tả sự kiện...',
              style: TextStyle(color: Colors.grey[700], fontSize: 14, height: 1.4),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            _buildIconTextRow(Icons.calendar_today_outlined, event['time_display'] ?? ''),
            const SizedBox(height: 8),
            _buildIconTextRow(Icons.location_on_outlined, '${event['commune'] ?? ''}, ${event['province'] ?? ''}'),
            const SizedBox(height: 8),
            _buildIconTextRow(Icons.people_alt_outlined, '${event['participants_count'] ?? 0} / ${event['max_participants'] ?? 0} Nông dân đã đăng ký'),
            const SizedBox(height: 16),
          ],
        ),
      );
    });
  }

  Widget _buildIconTextRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.green[700]),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87))),
      ],
    );
  }

  Widget _buildActionTools() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: controller.exportList,
            icon: const Icon(Icons.download, color: Colors.white, size: 20),
            label: const Text('Xuất danh sách', style: TextStyle(color: Colors.white, fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildParticipantsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()));
      }

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.participants.length,
          separatorBuilder: (context, index) => const Divider(height: 1, thickness: 1),
          itemBuilder: (context, index) {
            final p = controller.participants[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.orange[200],
                backgroundImage: p['avatar'] != null ? NetworkImage(p['avatar']) : null,
                child: p['avatar'] == null
                    ? Text(p['initials'], style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold))
                    : null,
              ),
              title: Text(p['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(p['location'], style: TextStyle(color: Colors.grey[700], fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(p['date'], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.black54),
                onPressed: () {},
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(4)),
                child: const IconButton(icon: Icon(Icons.chevron_left, size: 20), padding: EdgeInsets.zero, constraints: BoxConstraints(minWidth: 36, minHeight: 36), onPressed: null),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(4)),
                child: IconButton(icon: const Icon(Icons.chevron_right, size: 20, color: Colors.black87), padding: EdgeInsets.zero, constraints: BoxConstraints(minWidth: 36, minHeight: 36), onPressed: () {}),
              ),
            ],
          )
        ],
      ),
    );
  }
}