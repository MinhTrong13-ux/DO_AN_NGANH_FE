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
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: primaryGreen),
          );
        }
        if (controller.cartItems.isEmpty) {
          return _buildEmptyCart();
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  ...controller.cartItems.map((item) {
                    return _buildCartItemCard(item);
                  }).toList(),
                  const SizedBox(height: 16),
                  _buildOrderSummaryCard(),
                ],
              ),
            ),
            _buildCheckoutBottomBar(),
          ],
        );
      }),
    );
  }

  Widget _buildCartItemCard(Map<String, dynamic> item) {
    final int itemId = item['id'];
    final String name = item['product_name'] ?? 'Sản phẩm';
    final double price = double.tryParse(item['product_price']?.toString() ?? '0') ?? 0;
    final int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
    final double subtotal = price * quantity;
    final String? imageUrl = item['product_image'];
    return Dismissible(
      key: Key(itemId.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      onDismissed: (direction) {
        controller.removeItem(itemId);
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.circular(12),
        //   side: BorderSide(color: Colors.grey.shade200, width: 1),
        // ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${controller.formatPrice(price)}đ/đơn vị",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36),
                                onPressed: () {
                                  if (quantity > 1) {
                                    controller.updateQuantity(itemId, quantity - 1);
                                  } else {
                                    _showRemoveItemDialog(itemId);
                                  }
                                },
                              ),
                              Text(
                                "$quantity",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36),
                                onPressed: () {
                                  controller.updateQuantity(itemId, quantity + 1);
                                },
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${controller.formatPrice(subtotal)}đ",
                          style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildOrderSummaryCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Chi tiết đơn hàng",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Tạm tính", style: TextStyle(color: Colors.grey.shade700, fontSize: 16)),
                Text("${controller.formatPrice(controller.totalAmount)}đ",
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Phí vận chuyển", style: TextStyle(color: Colors.grey.shade700, fontSize: 16)),
                Text("Miễn phí", style: TextStyle(color: primaryGreen, fontSize: 16)),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Tổng cộng", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  "${controller.formatPrice(controller.totalAmount)}đ",
                  style: TextStyle(color: primaryGreen, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCheckoutBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: Obx(() => ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          onPressed: controller.isCheckingOut.value
              ? null
              : () => controller.checkout(),
          child: controller.isCheckingOut.value
              ? const CircularProgressIndicator(color: Colors.white)
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Tiến hành thanh toán",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: Colors.white),
            ],
          ),
        )),
      ),
    );
  }
  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey.shade200,
      child: Icon(Icons.image_outlined, color: Colors.grey.shade400, size: 40),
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