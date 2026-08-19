import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/store_controller.dart';

class StoreScreen extends StatelessWidget {
  final controller = Get.put(StoreController());
  final ScrollController _scrollController = ScrollController();

  StoreScreen({super.key}) {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        controller.fetchProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
            'Vật tư nông nghiệp',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            _buildHeader(),
            const SizedBox(height: 16),
            _buildCategories(),
            const SizedBox(height: 16),
            Divider(height: 1, thickness: 1, color: Colors.grey.shade300),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await controller.fetchCategories();
                  await controller.fetchProducts(isRefresh: true);
                },
                color: Colors.green,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('Sản phẩm nổi bật'),
                        const SizedBox(height: 12),
                        _buildProductList(),
                        Obx(() {
                          if (controller.isFetchingMore.value) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.0),
                              child: Center(child: CircularProgressIndicator(color: Colors.green)),
                            );
                          }
                          if (!controller.hasNextPage.value && controller.products.isNotEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Center(
                                  child: Text(
                                      'Đã tải hết sản phẩm',
                                      style: TextStyle(color: Colors.grey, fontSize: 12)
                                  )
                              ),
                            );
                          }
                          return const SizedBox(height: 20);
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                onChanged: (value) => controller.searchQuery.value = value,
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm vật tư, phân bón...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => controller.goToOrderHistory(),
            behavior: HitTestBehavior.opaque,
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 28,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => controller.goToCart(),
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  size: 28,
                  color: Colors.green,
                ),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Obx(() {
                    final int count = controller.cartItemCount;

                    if (count == 0) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count > 99 ? '99+' : count.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Obx(() {
      final currentSelectedId = controller.selectedCategoryId.value;
      if (controller.isLoadingCategories.value) {
        return const SizedBox(
          height: 40,
          child: Center(child: CircularProgressIndicator(color: Colors.green)),
        );
      }
      if (controller.categories.isEmpty) {
        return const SizedBox.shrink();
      }
      return SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: controller.categories.length + 1,
          itemBuilder: (context, index) {
            final isAll = index == 0;
            final cat = isAll ? null : controller.categories[index - 1];
            int? catId;
            if (!isAll && cat?['id'] != null) {
              catId = int.tryParse(cat!['id'].toString());
            }
            final catName = isAll ? 'Tất cả' : (cat?['name'] ?? '');
            final isSelected = currentSelectedId == catId;

            return Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: InkWell(
                onTap: () => controller.selectCategory(catId),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.green[700] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    catName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Obx(() => InkWell(
            onTap: controller.sortProductsByPrice,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                children: [
                  Text('Giá', style: TextStyle(fontSize: 14, color: Colors.green[700], fontWeight: FontWeight.w600)),
                  Icon(
                    controller.isPriceAscending.value ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: Colors.green[700],
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return Obx(() {
      if (controller.isLoadingProducts.value && controller.products.isEmpty) {
        return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Colors.green)));
      }

      if (controller.products.isEmpty) {
        return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Không có sản phẩm nào')));
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: controller.products.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final product = controller.products[index];
          return _buildProductCard(product);
        },
      );
    });
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final String name = product['name'] ?? 'Chưa có tên';
    final String priceRaw = product['price']?.toString() ?? '0';
    final String imageUrl = product['image'] ?? '';
    final int stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              height: 150,
              width: double.infinity,
              color: Colors.grey[200],
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl, fit: BoxFit.fitHeight, errorBuilder: (c, e, s) => const Icon(Icons.image_not_supported, color: Colors.grey))
                  : const Icon(Icons.image, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          controller.formatPrice(priceRaw),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800]),
                        ),
                        const Text(' đ', style: TextStyle(fontSize: 14, color: Colors.black87)),
                      ],
                    ),
                    Text(
                      stock > 0 ? 'Số lượng: $stock' : 'Hết hàng',
                      style: TextStyle(fontSize: 14, color: stock > 0 ? Colors.black : Colors.red),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton.icon(
                        onPressed: stock > 0
                            ? () { controller.addToCart(product['id'], quantity: 1); }
                            : null,
                        icon: Icon(Icons.add_shopping_cart, size: 18, color: stock > 0 ? Colors.green[700] : Colors.grey),
                        label: Text('Thêm', style: TextStyle(color: stock > 0 ? Colors.green[700] : Colors.grey, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: stock > 0 ? Colors.green[700]! : Colors.grey),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: ElevatedButton.icon(
                        onPressed: stock > 0 ? () => controller.buyNow(product) : null,
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18, color: Colors.white),
                        label: const Text('Mua', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: stock > 0 ? Colors.green[800] : Colors.grey,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}