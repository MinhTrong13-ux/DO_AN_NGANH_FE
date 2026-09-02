import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CartScreen extends StatelessWidget {
  CartScreen({Key? key}) : super(key: key);

  final CartController controller = Get.put(CartController());

  final Color primaryGreen = const Color(0xFF1B5E20);
  final Color backgroundColor = const Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryGreen),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Giỏ hàng",
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: primaryGreen),
            onPressed: () => _showClearCartDialog(context),
          )
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.cartItems.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: primaryGreen),
          );
        }

        if (controller.cartItems.isEmpty) {
          return _buildEmptyCart();
        }

        final groupedList = controller.groupedByStore;

        return Column(
          children: [
            Expanded(
              // Thêm RefreshIndicator để pull-to-refresh
              child: RefreshIndicator(
                color: primaryGreen,
                onRefresh: () async {
                  await controller.fetchCart(isRefresh: true);
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(), // Bắt buộc cho RefreshIndicator
                  // Cộng thêm 1 item ở cuối để hiển thị Loading / Đã tải hết
                  itemCount: groupedList.length + 1,
                  itemBuilder: (context, index) {

                    // Xử lý hiển thị phần Load More ở cuối danh sách
                    if (index == groupedList.length) {
                      return Obx(() {
                        if (controller.isFetchingMore.value) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(
                              child: CircularProgressIndicator(color: primaryGreen),
                            ),
                          );
                        }
                        if (!controller.hasNextPage.value && controller.cartItems.isNotEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: Center(
                              child: Text(
                                'Đã tải hết giỏ hàng',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ),
                          );
                        }
                        return const SizedBox(height: 20); // Khoảng trống an toàn nếu không tải thêm
                      });
                    }

                    // Render các cửa hàng như bình thường
                    return _buildStoreGroupCard(groupedList[index]);
                  },
                ),
              ),
            ),
            _buildECommerceBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildStoreGroupCard(Map<String, dynamic> storeGroup) {
    final int storeId = storeGroup['store_id'];
    final String storeName = storeGroup['store_name'];
    final List<Map<String, dynamic>> items = storeGroup['items'];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: controller.isStoreFullySelected(storeId),
                  activeColor: primaryGreen,
                  onChanged: (bool? value) {
                    controller.toggleStoreSelection(storeId, value);
                  },
                ),
                Icon(Icons.storefront, color: primaryGreen, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    storeName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1),
          ...items.map((item) => _buildCartItemCard(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(Map<String, dynamic> item) {
    final int itemId = item['id'];
    final String name = item['product_name'] ?? 'Sản phẩm';
    final double price = double.tryParse(item['product_price']?.toString() ?? '0') ?? 0;
    final int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
    final String? imageUrl = item['image'];

    return Dismissible(
      key: Key(itemId.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade400,
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      onDismissed: (direction) {
        controller.removeItem(itemId);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: controller.selectedItemIds.contains(itemId),
              activeColor: primaryGreen,
              onChanged: (bool? value) {
                controller.toggleSelection(itemId);
              },
            ),
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                )
                    : _buildPlaceholderImage(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${controller.formatPrice(price)}đ",
                    style: TextStyle(
                        color: primaryGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.w600
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32),
                          onPressed: () {
                            if (quantity > 1) {
                              controller.updateQuantity(itemId, quantity - 1);
                            } else {
                              _showRemoveItemDialog(itemId);
                            }
                          },
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            "$quantity",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32),
                          onPressed: () {
                            controller.updateQuantity(itemId, quantity + 1);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildECommerceBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Row(
              children: [
                Checkbox(
                  value: controller.isAllSelected,
                  activeColor: primaryGreen,
                  onChanged: (bool? value) {
                    controller.toggleSelectAll();
                  },
                ),
                const Text("Tất cả", style: TextStyle(fontSize: 15)),
              ],
            ),
            const Spacer(),

            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text("Tổng thanh toán", style: TextStyle(fontSize: 13, color: Colors.grey)),
                Text(
                  "${controller.formatPrice(controller.totalAmount)}đ",
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () => controller.goToCheckout(),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                color: controller.selectedItemIds.isEmpty ? Colors.grey : primaryGreen,
                child: Text(
                  "Mua hàng (${controller.totalItemsCount})",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey.shade200,
      child: Icon(Icons.image_outlined, color: Colors.grey.shade400, size: 30),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "Giỏ hàng của bạn đang trống",
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(),
            child: const Text("Tiếp tục mua sắm", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _showClearCartDialog(BuildContext context) {
    if (controller.cartItems.isEmpty) return;
    Get.defaultDialog(
      title: "Dọn sạch giỏ hàng",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      middleText: "Bạn có chắc chắn muốn xóa toàn bộ sản phẩm khỏi giỏ hàng?",
      textConfirm: "Xóa tất cả",
      textCancel: "Hủy",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.black87,
      onConfirm: () {
        controller.clearCart();
        Get.back();
      },
    );
  }

  void _showRemoveItemDialog(int itemId) {
    Get.defaultDialog(
      title: "Xóa sản phẩm",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      middleText: "Bạn muốn xóa sản phẩm này khỏi giỏ hàng?",
      textConfirm: "Xóa",
      textCancel: "Hủy",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      cancelTextColor: Colors.black87,
      onConfirm: () {
        controller.removeItem(itemId);
        Get.back();
      },
    );
  }
}