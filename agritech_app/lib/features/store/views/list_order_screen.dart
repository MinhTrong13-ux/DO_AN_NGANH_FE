import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/list_order_controller.dart';

class OrderScreen extends StatelessWidget {
  OrderScreen({super.key});
  final ListOrderController controller = Get.put(ListOrderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Quản lý đơn hàng',
          style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm mã đơn, số điện thoại khách...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onSubmitted: (value) {
                controller.searchOrders(value);
              },
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Obx(() => Row(
              children: List.generate(tabStatusMapping.length, (index) {
                final tab = tabStatusMapping[index];
                final isSelected = controller.selectedTabIndex.value == index;
                return GestureDetector(
                  onTap: () => controller.changeTab(index),
                  child: _buildFilterChip(tab['tab']!, isSelected),
                );
              }),
            )),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.orders.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: Colors.green));
              }

              if (controller.orders.isEmpty) {
                return const Center(child: Text('Không có đơn hàng nào'));
              }

              return RefreshIndicator(
                color: Colors.green[800],
                onRefresh: () => controller.fetchOrders(isRefresh: true),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                      controller.loadMore();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: controller.orders.length + 1,
                    itemBuilder: (context, index) {
                      if (index == controller.orders.length) {
                        return Obx(() {
                          if (controller.isFetchingMore.value) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: Center(child: CircularProgressIndicator(color: Colors.green)),
                            );
                          }
                          if (!controller.hasNextPage.value && controller.orders.isNotEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: Center(
                                child: Text(
                                  'Đã tải hết đơn hàng',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ),
                            );
                          }
                          return const SizedBox(height: 16);
                        });
                      }

                      return _buildOrderCard(context, controller.orders[index]);
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.green[800] : Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    String status = order['status'] ?? 'pending';
    String statusName = OrderStatus.statusNames[status] ?? 'Không rõ';
    Color statusColor = OrderStatus.getStatusColor(status);

    // Xác định xem trạng thái hiện tại có phải trạng thái cuối cùng không
    List<String> allStatuses = OrderStatus.statusNames.keys.toList();
    int currentStatusIndex = allStatuses.indexOf(status);
    bool isLastStatus = currentStatusIndex == allStatuses.length - 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('#DH-${order['id']}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(12)),
                child: Text(statusName, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(order['customer_name'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(order['customer_phone'] ?? '', style: TextStyle(color: Colors.grey[700], fontSize: 14)),
          const SizedBox(height: 12),
          if (order['items'] != null && order['items'] is List)
            ...((order['items'] as List).map((product) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        product['image'] ?? '',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey[350],
                          child: const Icon(Icons.image_not_supported, size: 24, color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['product_name'] ?? 'Tên sản phẩm',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${product['price'] ?? 0}',
                            style: TextStyle(fontSize: 13, color: Colors.green[800]),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'x${product['quantity'] ?? 1}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            })),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Thanh toán: ${order['payment_method'] ?? 'Không rõ'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(height: 1, thickness: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tổng tiền', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text('${order['total'] ?? ''}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800])),
                ],
              ),
              Text(order['date'] ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => _showStatusUpdateBottomSheet(context, order),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('Đổi trạng thái'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: isLastStatus
                      ? null
                      : () async {
                    String nextStatus = allStatuses[currentStatusIndex + 1];
                    await controller.changeOrderStatus(order['id'], nextStatus);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[900],
                    disabledBackgroundColor: Colors.grey[400],
                  ),
                  child: Text(
                      isLastStatus ? 'Hoàn tất' : 'Chuyển tiếp',
                      style: const TextStyle(color: Colors.white)
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _showStatusUpdateBottomSheet(BuildContext context, Map<String, dynamic> order) {
    String currentSelectedStatus = order['status'] ?? 'pending';
    Get.bottomSheet(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Cập nhật trạng thái', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Get.back()),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: OrderStatus.statusNames.length,
                    itemBuilder: (context, index) {
                      String statusKey = OrderStatus.statusNames.keys.elementAt(index);
                      String statusName = OrderStatus.statusNames[statusKey]!;
                      IconData icon = OrderStatus.statusIcons[statusKey]!;
                      bool isSelected = currentSelectedStatus == statusKey;

                      return InkWell(
                        onTap: () => setState(() => currentSelectedStatus = statusKey),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          color: isSelected ? Colors.green[50] : Colors.transparent,
                          child: Row(
                            children: [
                              Icon(icon, color: isSelected ? Colors.green[800] : Colors.grey[700]),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  statusName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: isSelected ? Colors.green[800] : Colors.black87,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isSelected) Icon(Icons.check_circle, color: Colors.green[800]),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (currentSelectedStatus != order['status']) {
                          bool success = await controller.changeOrderStatus(order['id'], currentSelectedStatus);
                          if (success) {
                            Get.back();
                          }
                        } else {
                          Get.back();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[800],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Cập nhật', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }
}