import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_history_controller.dart';

class OrderHistoryScreen extends StatelessWidget {
  OrderHistoryScreen({Key? key}) : super(key: key);
  final OrderHistoryController controller = Get.put(OrderHistoryController());
  final Color primaryGreen = const Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryGreen),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Lịch sử đơn hàng",
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(child: _buildOrderList()),
          _buildPaginationBar(),
        ],
      ),
    );
  }
  Widget _buildTabs() {
    return Container(
      height: 60,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: controller.tabStatusMapping.length,
        itemBuilder: (context, index) {
          return Obx(() {
            bool isSelected = controller.selectedTabIndex.value == index;
            return GestureDetector(
              onTap: () => controller.changeTab(index),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? primaryGreen : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  controller.tabStatusMapping[index]['tab']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildOrderList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.orders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text("Không có đơn hàng nào", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.orders.length,
        itemBuilder: (context, index) => _buildOrderCard(controller.orders[index]),
      );
    });
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    String statusKey = order['status'] ?? '';
    String uiStatus = controller.getStatusText(statusKey);
    bool isCancelled = statusKey == 'cancelled';
    var items = order['items'] as List<dynamic>? ?? [];
    var firstItem = items.isNotEmpty ? items[0] : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#ĐH-${order['id']}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      decoration: isCancelled ? TextDecoration.lineThrough : null,
                      color: isCancelled ? Colors.grey : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(order['date'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
              _buildStatusBadge(statusKey, uiStatus),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: firstItem != null && firstItem['product_image'] != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(firstItem['product_image'], fit: BoxFit.cover),
                  )
                      : const Icon(Icons.image_outlined, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstItem?['product_name'] ?? 'Đơn hàng trống',
                        style: const TextStyle(fontSize: 15, color: Colors.black87),
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text("Số lượng: ${firstItem?['quantity'] ?? 0}", style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Tổng tiền", style: TextStyle(fontSize: 15, color: Colors.grey)),
              Text("${order['total'] ?? 0} đ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGreen)),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: _buildActionButton(statusKey, order['id']),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String statusKey, String statusText) {
    Color bgColor = Colors.grey.shade100;
    Color textColor = Colors.grey.shade700;
    if (statusKey == 'completed') { bgColor = Colors.green.shade50; textColor = Colors.green.shade700; }
    else if (['pending', 'waiting_payment'].contains(statusKey)) { bgColor = Colors.orange.shade50; textColor = Colors.orange.shade700; }
    else if (['confirmed', 'shipping'].contains(statusKey)) { bgColor = Colors.blue.shade50; textColor = Colors.blue.shade700; }
    else if (['cancelled', 'returned'].contains(statusKey)) { bgColor = Colors.red.shade50; textColor = Colors.red.shade400; }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: textColor, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(statusText, style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildActionButton(String statusKey, int orderId) {
    if (['pending', 'waiting_payment'].contains(statusKey)) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC62828), elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _confirmAction('Hủy đơn hàng', 'Bạn có chắc chắn muốn hủy?', 'Hủy đơn', Colors.red, () => controller.cancelOrder(orderId)),
        child: const Text("Hủy đơn", style: TextStyle(color: Colors.white)),
      );
    }
    if (['completed', 'confirmed'].contains(statusKey)) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade400),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _confirmAction('Hoàn hàng', 'Yêu cầu hoàn trả đơn hàng này?', 'Xác nhận', primaryGreen, () => controller.returnOrder(orderId)),
        child: const Text("Hoàn hàng", style: TextStyle(color: Colors.black87)),
      );
    }
    return const SizedBox.shrink();
  }

  void _confirmAction(String title, String content, String confirmText, Color color, VoidCallback onConfirm) {
    Get.defaultDialog(
      title: title, middleText: content, textCancel: 'Không', textConfirm: confirmText,
      confirmTextColor: Colors.white, buttonColor: color, cancelTextColor: Colors.black87,
      onConfirm: () { Get.back(); onConfirm(); },
    );
  }

  Widget _buildPaginationBar() {
    return Obx(() {
      if (!controller.hasNext.value && !controller.hasPrevious.value) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey[200]!))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: controller.hasPrevious.value ? () => controller.goToPage(controller.currentPage.value - 1) : null,
              icon: const Icon(Icons.chevron_left, size: 20), label: const Text('Trước'),
            ),
            Text('Trang ${controller.currentPage.value}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            OutlinedButton(
              onPressed: controller.hasNext.value ? () => controller.goToPage(controller.currentPage.value + 1) : null,
              child: const Row(children: [Text('Sau'), SizedBox(width: 4), Icon(Icons.chevron_right, size: 20)]),
            ),
          ],
        ),
      );
    });
  }
}