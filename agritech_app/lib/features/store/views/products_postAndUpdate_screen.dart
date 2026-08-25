import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/products_postAndUpdate_controller.dart';

class ProductFormScreen extends StatelessWidget {
  ProductFormScreen({super.key});

  final ProductFormController controller = Get.put(ProductFormController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Ảnh sản phẩm'),
              const SizedBox(height: 8),
              _buildImagePickerBox(context),

              const SizedBox(height: 20),
              _buildLabel('Tên sản phẩm'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: controller.nameController,
                hintText: 'Nhập tên sản phẩm (VD: Cà chua hữu cơ)',
              ),

              const SizedBox(height: 20),
              _buildLabel('Danh mục'),
              const SizedBox(height: 8),
              _buildCategoryDropdown(),

              const SizedBox(height: 20),
              _buildLabel('Giá bán (VNĐ)'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: controller.priceController,
                hintText: '0',
                suffixText: 'VNĐ',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),
              _buildLabel('Số lượng'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: controller.stockController,
                hintText: '0',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Divider(),
              ),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black12,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => Text(
        controller.isUpdate.value ? 'Cập nhật sản phẩm' : 'Đăng sản phẩm',
        style: TextStyle(
          color: Colors.green[800],
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      )),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildImagePickerBox(BuildContext context) {
    return Obx(() {
      final selectedFile = controller.selectedImage.value;
      final existingImageUrl = controller.existingImageUrl.value;

      return GestureDetector(
        onTap: () => _showImageSourceBottomSheet(context),
        child: Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selectedFile != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    selectedFile,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                _buildChangeImageOverlay(),
              ]
              else if (existingImageUrl != null && existingImageUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    existingImageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  ),
                ),
                _buildChangeImageOverlay(),
              ]
              else ...[
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey[600]),
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 14, color: Colors.black87),
                          children: [
                            TextSpan(
                              text: 'Tải ảnh lên ',
                              style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(text: 'hoặc kéo thả'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildChangeImageOverlay() {
    return Positioned(
      right: 8,
      top: 8,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.edit, color: Colors.white, size: 18),
      ),
    );
  }

  void _showImageSourceBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Get.back();
                controller.pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.green),
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                // TODO: Nếu bạn muốn hỗ trợ camera, bạn cần viết thêm hàm pickImage(ImageSource.camera) trong controller
                Get.back();
                controller.pickImage();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      if (controller.isCategoriesLoading.value) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green),
              ),
              SizedBox(width: 12),
              Text("Đang tải danh mục...", style: TextStyle(color: Colors.grey)),
            ],
          ),
        );
      }

      if (controller.categories.isEmpty) {
        return const Text("Không có danh mục nào.", style: TextStyle(color: Colors.red));
      }
      return DropdownButtonFormField<int>(
        value: controller.selectedCategoryId.value,
        hint: const Text('Chọn danh mục'),
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.green[700]!),
          ),
        ),
        items: controller.categories.map((category) {
          return DropdownMenuItem<int>(
            value: category['id'],
            child: Text(category['name'] ?? 'Không tên'),
          );
        }).toList(),
        onChanged: (newValue) {
          controller.selectedCategoryId.value = newValue;
        },
      );
    });
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    String? suffixText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400]),
        suffixText: suffixText,
        suffixStyle: TextStyle(color: Colors.grey[600]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.green[700]!),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: Obx(() => ElevatedButton.icon(
            onPressed: controller.isSubmitting.value ? null : controller.submitForm,
            icon: controller.isSubmitting.value
                ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
            )
                : const Icon(Icons.check_circle_outline, color: Colors.white),
            label: Text(
              controller.isSubmitting.value
                  ? 'Đang xử lý...'
                  : (controller.isUpdate.value ? 'Cập nhật sản phẩm' : 'Đăng sản phẩm'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[800],
              disabledBackgroundColor: Colors.green[400],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 0,
            ),
          )),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => Get.back(),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.brown[300]!),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: Text(
              'Hủy',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown[700]),
            ),
          ),
        ),
      ],
    );
  }
}