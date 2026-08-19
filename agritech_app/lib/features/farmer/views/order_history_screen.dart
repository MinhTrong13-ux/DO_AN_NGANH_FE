import 'package:agritech_app/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_history_controller.dart';
class OrderHistoryScreen extends StatelessWidget {
  OrderHistoryScreen({Key? key}) : super(key: key);
  final OrderHistoryController controller = Get.put(OrderHistoryController());
  final Color primaryGreen = const Color(0xFF1B5E20);
  final Color backgroundColor = const Color(0xFFF5F6F8);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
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
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final displayOrders = controller.filteredOrders;
              if (displayOrders.isEmpty) {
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
                itemCount: displayOrders.length,
                itemBuilder: (context, index) {
                  return _buildOrderCard(displayOrders[index]);
                },
              );
            }),
          ),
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
              onTap: () => controller.selectedTabIndex.value = index,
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  Text(
                    AppUtils.formatDate(order['created_at']),
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
              _buildStatusBadge(statusKey, uiStatus),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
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
                        firstItem != null ? firstItem['product_name'] ?? 'Sản phẩm' : 'Đơn hàng trống',
                        style: const TextStyle(fontSize: 15, color: Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Số lượng: ${firstItem != null ? firstItem['quantity'] ?? 0 : 0}",
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text("Tổng tiền", style: TextStyle(fontSize: 15, color: Colors.grey)),
              Text(
                "${order['total'] ?? 0} đ",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGreen),
              ),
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
    Color bgColor;
    Color textColor;

    switch (statusKey) {
      case 'completed':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      case 'pending':
      case 'waiting_payment':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      case 'confirmed':
      case 'shipping':
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        break;
      case 'cancelled':
      case 'returned':
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade400;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String statusKey, int orderId) {
    if (statusKey == 'pending' || statusKey == 'waiting_payment') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC62828),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          elevation: 0,
        ),
        onPressed: () => _confirmAction(
          title: 'Hủy đơn hàng',
          content: 'Bạn có chắc chắn muốn hủy đơn hàng này không?',
          confirmText: 'Hủy đơn',
          onConfirm: () => controller.cancelOrder(orderId),
          color: Colors.red,
        ),
        child: const Text("Hủy đơn", style: TextStyle(color: Colors.white)),
      );
    }

    if (statusKey == 'completed' || statusKey == 'confirmed') {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade400),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        ),
        onPressed: () => _confirmAction(
          title: 'Hoàn trả hàng',
          content: 'Bạn có muốn yêu cầu hoàn trả đơn hàng này?',
          confirmText: 'Xác nhận',
          onConfirm: () => controller.returnOrder(orderId),
          color: primaryGreen,
        ),
        child: const Text("Hoàn hàng", style: TextStyle(color: Colors.black87)),
      );
    }
    return const SizedBox.shrink();
  }
  void _confirmAction({
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
    required Color color,
  }) {
    Get.defaultDialog(
      title: title,
      middleText: content,
      textCancel: 'Không',
      textConfirm: confirmText,
      confirmTextColor: Colors.white,
      buttonColor: color,
      cancelTextColor: Colors.black87,
      onConfirm: () {
        Get.back();
        onConfirm();
      },
    );
  }
}