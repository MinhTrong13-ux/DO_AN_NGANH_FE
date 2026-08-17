import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/task_detail_controller.dart';

class TaskDetailScreen extends StatelessWidget {
  TaskDetailScreen({super.key});

  final TaskDetailController controller = Get.put(TaskDetailController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Chi tiết công việc',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Obx(() {
        final task = controller.task;
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildMainInfoCard(task),
                    const SizedBox(height: 16),
                    _buildLocationCard(task),
                    const SizedBox(height: 16),
                    _buildDescriptionCard(task),
                  ],
                ),
              ),
            ),
            _buildBottomActions(context, task),
          ],
        );
      }),
    );
  }

  Widget _buildMainInfoCard(Map<String, dynamic> task) {
    final taskName = task['standard_process_title'] ?? 'Công việc không tên';
    final status = task['status'] ?? 'PENDING';
    final startDate = task['work_date'] ?? 'Chưa xác định';
    final endDate = task['actual_date'] ?? 'Chưa xác định';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            taskName,
            style: TextStyle(
              color: Colors.green[800],
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatusBadge(status),
              const SizedBox(width: 12),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildDateBox(
                  icon: Icons.calendar_today,
                  iconColor: Colors.green,
                  iconBgColor: Colors.green.withValues(alpha: 0.15),
                  label: 'Ngày làm',
                  date: startDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateBox(
                  icon: Icons.event_available,
                  iconColor: Colors.brown[600]!,
                  iconBgColor: Colors.orange.withValues(alpha: 0.15),
                  label: 'Ngày hoàn thành',
                  date: endDate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(Map<String, dynamic> task) {
    final fieldName = task['field_name']?.isNotEmpty == true
        ? task['field_name']
        : 'Đang cập nhật...';

    final areaName = task['area_name']?.isNotEmpty == true
        ? task['area_name']
        : 'Khu vực chung';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.location_on_outlined, color: Colors.brown[600], size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('VỊ TRÍ', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  fieldName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  areaName,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(Map<String, dynamic> task) {
    final description = task['standard_process_description'] ?? 'Chưa có mô tả chi tiết cho công việc này.';

    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: Colors.green[800]),
              const SizedBox(width: 8),
              const Text(
                'Mô tả chi tiết',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4A4A4A),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, Map<String, dynamic> task) {
    final isCompleted = task['status'] == 'COMPLETED';

    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => controller.showAddExpenseBottomSheet(context),
              icon: Icon(Icons.add_circle_outline, color: Colors.green[800]),
              label: Text(
                'THÊM CHI PHÍ',
                style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.green[800]!, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: isCompleted || controller.isCompleting.value
                  ? null
                  : () => controller.completeTask(),
              icon: controller.isCompleting.value
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.check_circle_outline, color: Colors.white),
              label: Text(
                isCompleted ? 'ĐÃ HOÀN THÀNH' : 'HOÀN THÀNH CÔNG VIỆC',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? Colors.grey : Colors.green[800],
                disabledBackgroundColor: Colors.grey[400],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
    );
  }

  Widget _buildStatusBadge(String status) {
    String label = 'Đang thực hiện';
    Color color = Colors.orange;

    if (status == 'COMPLETED') {
      label = 'Đã hoàn thành';
      color = Colors.green;
    } else if (status == 'TODO') {
      label = 'Chưa bắt đầu';
      color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }


  Widget _buildDateBox({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String label,
    required String date,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(date, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}