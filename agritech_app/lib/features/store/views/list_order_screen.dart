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
                controller.searchQuery.value = value;
                controller.fetchOrders(search: value, page: 1);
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
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: Colors.green));
              }

              if (controller.orders.isEmpty) {
                return const Center(child: Text('Không có đơn hàng nào'));
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.orders.length,
                itemBuilder: (context, index) {
                  return _buildOrderCard(context, controller.orders[index]);
                },
              );
            }),
          ),

          _buildPaginationBar(),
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
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[900]),
                  child: const Text('Xác nhận', style: TextStyle(color: Colors.white)),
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
                            controller.fetchOrders(page: controller.currentPage.value);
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

  Widget _buildPaginationBar() {
    return Obx(() {
      if (!controller.hasNext.value && !controller.hasPrevious.value) {
        return const SizedBox.shrink();
      }
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[300]!)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: controller.hasPrevious.value
                  ? () => controller.goToPage(controller.currentPage.value - 1)
                  : null,
              icon: const Icon(Icons.chevron_left, size: 20),
              label: const Text('Trước'),
            ),
            Text(
              'Trang ${controller.currentPage.value}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            OutlinedButton(
              onPressed: controller.hasNext.value
                  ? () => controller.goToPage(controller.currentPage.value + 1)
                  : null,
              child: const Row(
                children: [
                  Text('Sau'),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}