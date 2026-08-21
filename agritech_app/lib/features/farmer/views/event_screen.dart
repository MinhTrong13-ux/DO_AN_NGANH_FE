import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/event_controller.dart';
import '../../../shared/views/custom_dropdown_field.dart';

class EventScreen extends StatelessWidget {
  EventScreen({Key? key}) : super(key: key);

  final EventController controller = Get.put(EventController());
  final Color primaryColor = const Color(0xFF1E702D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Sự kiện & Hội thảo',
          style: TextStyle(
              color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade200, height: 1),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  onChanged: controller.onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm sự kiện, công ty tổ chức...',
                    hintStyle: TextStyle(
                        color: Colors.grey.shade500, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: primaryColor),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Obx(() =>
                          CustomDropdownField<int>(
                            label: 'Tỉnh',
                            hintText: 'Tất cả',
                            value: controller.selectedProvinceId.value,
                            items: controller.provinces.map((province) {
                              return DropdownMenuItem<int>(
                                value: province['id'],
                                child: Text(
                                  province['name'].toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              controller.onProvinceChanged(val);
                              controller.fetchEvents();
                            },
                          )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(() =>
                          CustomDropdownField<int>(
                            label: 'Xã',
                            hintText: 'Tất cả',
                            value: controller.selectedCommuneId.value,
                            items: controller.communes.map((commune) {
                              return DropdownMenuItem<int>(
                                value: commune['id'],
                                child: Text(
                                  commune['name'].toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              controller.selectedCommuneId.value = val;
                              controller.fetchEvents();
                            },
                          )),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                    child: CircularProgressIndicator(color: primaryColor));
              }
              if (controller.events.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 48,
                          color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text("Không tìm thấy sự kiện nào",
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.events.length,
                itemBuilder: (context, index) {
                  return _buildEventCard(controller.events[index], index);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, int index) {
    bool isJoined = event['is_joined'] == true;
    bool isFull = event['is_full'] == true;
    String status = event['status'] ?? '';
    Color badgeColor;

    Widget participantText = Row(
      children: [
        Icon(
          Icons.people_alt_outlined,
          size: 16,
          color: isFull ? Colors.red : Colors.blue.shade700,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              children: [
                TextSpan(
                  text: '${event['participants_count']} / ${event['max_participants']} ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isFull ? Colors.red : Colors.black87,
                  ),
                ),
                TextSpan(text: isFull ? 'chỗ (Đã hết chỗ)' : 'chỗ đã đăng ký'),
              ],
            ),
          ),
        ),
      ],
    );

// LOGIC NÚT BẤM
    String buttonText = status == 'ĐANG DIỄN RA' ? 'Tham Gia Ngay' : 'Tham Gia';
    Color buttonColor = primaryColor;
    bool isDisable = false;

    if (isJoined) {
      buttonText = 'Hủy Tham Gia';
      buttonColor = Colors.orange.shade700;
      isDisable = false;
    } else if (isFull) {
      buttonText = 'Đã Hết Chỗ';
      buttonColor = Colors.red.shade400;
      isDisable = true;
    }

    Widget actionButtons;
    if (status == 'SẮP DIỄN RA') {
      badgeColor = Colors.orange.shade700;
      actionButtons = Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: isDisable ? null : () =>
                  controller.joinEvent(index, event['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                disabledBackgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey.shade400),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text(
                  'Xem Chi Tiết', style: TextStyle(color: Colors.black87)),
            ),
          ),
        ],
      );
    } else if (status == 'ĐANG DIỄN RA') {
      badgeColor = primaryColor;
      actionButtons = SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isDisable ? null : () =>
              controller.joinEvent(index, event['id']),
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            disabledBackgroundColor: buttonColor,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6)),
          ),
          child: Text(
            buttonText,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    } else {
      badgeColor = Colors.grey.shade600;
      actionButtons = const SizedBox();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12)),
                child: Image.network(
                  event['image_url'] ?? '',
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) =>
                      Container(height: 160, color: Colors.grey.shade300),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (status == 'ĐANG DIỄN RA') ...[
                        const Icon(Icons.circle, size: 8, color: Colors.white),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        status,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.business, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      event['organizer'] ?? 'Đang cập nhật',
                      style: TextStyle(color: Colors.grey.shade700,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  event['title'] ?? '',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, height: 1.3),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.access_time, size: 16,
                        color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event['time_display'] ?? '',
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16,
                        color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      '${event['commune']}, ${event['province']}',
                      style: TextStyle(
                          color: Colors.grey.shade700, fontSize: 13),
                    ),
                  ],
                ),
                if (event['content'] != null && event['content']
                    .toString()
                    .isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    event['content'],
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                participantText,

                if (status != 'ĐÃ KẾT THÚC') ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  actionButtons,
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}