import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/company_home_controller.dart';
import '../../../shared/views/custom_event_card.dart';

class CompanyHomeScreen extends StatelessWidget {
  CompanyHomeScreen({super.key});

  final CompanyHomeController controller = Get.put(CompanyHomeController());
  final Color primaryGreen = const Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Sự kiện của tôi',
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.myEvents.isEmpty) {
          return Center(child: CircularProgressIndicator(color: primaryGreen));
        }

        if (controller.myEvents.isEmpty) {
          return Center(
            child: Text(
              'Bạn chưa tạo sự kiện nào.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          );
        }

        return RefreshIndicator(
          color: primaryGreen,
          onRefresh: () => controller.fetchMyEvents(isRefresh: true),
          child: ListView.builder(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            itemCount: controller.myEvents.length + 1,
            itemBuilder: (context, index) {
              if (index == controller.myEvents.length) {
                return Obx(() {
                  if (controller.isFetchingMore.value) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: CircularProgressIndicator(color: primaryGreen),
                      ),
                    );
                  }
                  if (!controller.hasNextPage.value && controller.myEvents.isNotEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Center(
                        child: Text(
                          'Đã tải hết sự kiện',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    );
                  }
                  return const SizedBox(height: 20);
                });
              }

              final event = controller.myEvents[index];
              return CustomEventCard(
                event: event,
                trailingAction: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        controller.goToParticipantList(event);
                      },
                      icon: Icon(Icons.people_alt, color: Colors.blue[700], size: 18),
                      label: Text('Người đăng ký', style: TextStyle(color: Colors.blue[700])),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        controller.goToUpdateEvent(event);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[600],
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                      label: const Text('Sửa', style: TextStyle(color: Colors.white)),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showDeleteDialog(event['id']),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.delete, color: Colors.white, size: 16),
                      label: const Text('Xóa', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }

  void _showDeleteDialog(int eventId) {
    Get.defaultDialog(
      title: "Xóa sự kiện",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      middleText: "Bạn có chắc chắn muốn xóa sự kiện này không? Hành động này không thể hoàn tác.",
      textConfirm: "Xóa",
      textCancel: "Hủy",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.black87,
      onConfirm: () {
        Get.back();
        controller.goToDeleteEvent(eventId);
      },
    );
  }
}