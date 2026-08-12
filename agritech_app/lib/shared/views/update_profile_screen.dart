import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/update_profile_controller.dart';
import 'package:get/get.dart';

class UpdateProfileScreen extends StatelessWidget {
  final UpdateProfileController controller = Get.put(UpdateProfileController());

  UpdateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Chỉnh sửa hồ sơ',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey[300], height: 1),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildAvatarSection(),
              const SizedBox(height: 20),
              _buildFormSection(),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAvatarSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Obx(() {
                // KIỂM TRA AN TOÀN URL TRƯỚC KHI HIỂN THỊ
                final selectedImage = controller.selectedImage.value;
                final avatarUrl = controller.profileController.userAvatarUrl.value;

                ImageProvider? imageProvider;

                if (selectedImage != null) {
                  // 1. Nếu có ảnh vừa chọn từ máy (thư viện/camera)
                  imageProvider = FileImage(selectedImage);
                } else if (avatarUrl.isNotEmpty && avatarUrl.startsWith('http')) {
                  // 2. Nếu có ảnh từ API và URL hợp lệ
                  imageProvider = NetworkImage(avatarUrl);
                }

                return CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200], // Màu nền dự phòng
                  backgroundImage: imageProvider,
                  // 3. Nếu cả 2 đều không có, hiển thị Icon mặc định
                  child: imageProvider == null
                      ? const Icon(Icons.person, size: 50, color: Colors.grey)
                      : null,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () {
            _showImagePickerDialog();
          },
          child: const Text(
            'Thay đổi ảnh đại diện',
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(label: 'Họ và tên', ctrl: controller.nameController),
          const SizedBox(height: 16),

          _buildTextField(label: 'Số điện thoại', ctrl: controller.phoneController, keyboardType: TextInputType.phone),
          const SizedBox(height: 16),

          _buildTextField(label: 'Email', ctrl: controller.emailController, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),

          Obx(() => _buildDropdown(
            label: 'Tỉnh',
            hintText: 'Chọn Tỉnh',
            value: controller.selectedProvinceId.value,
            items: controller.provinces,
            onChanged: controller.onProvinceChanged,
          )),
          const SizedBox(height: 16),

          Obx(() => _buildDropdown(
            label: 'Xã',
            hintText: 'Chọn Xã',
            value: controller.selectedCommuneId.value,
            items: controller.communes,
            onChanged: (newVal) {
              if (newVal != null) {
                controller.selectedCommuneId.value = newVal;
              }
            },
          )),
          const SizedBox(height: 16),

          _buildTextField(label: 'Địa chỉ chi tiết', ctrl: controller.addressController, maxLines: 4),
          const SizedBox(height: 16),

          if (controller.currentRole == 'store') ...[
            const Divider(thickness: 1, height: 32),
            const Text(
              'Thông tin thanh toán',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            Obx(() => _buildDropdown(
              label: 'Ngân hàng',
              hintText: 'Chọn ngân hàng',
              value: controller.selectedBankId.value,
              items: controller.banks,
              onChanged: controller.onBankChanged,
            )),
            const SizedBox(height: 16),

            _buildTextField(
              label: 'Số tài khoản',
              ctrl: controller.bankAccountNoController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              label: 'Tên chủ tài khoản (VIẾT HOA KHÔNG DẤU)',
              ctrl: controller.bankAccountNameController,
            ),
            const SizedBox(height: 16),
          ],

          Obx(() => SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isSubmitting.value ? null : () => controller.updateProfile(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                disabledBackgroundColor: Colors.grey[400],
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: controller.isSubmitting.value
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Lưu thay đổi',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          )),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Get.back(),
              child: const Text(
                'Hủy bỏ',
                style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController ctrl,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.black)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hintText,
    required int? value,
    required List<Map<String, dynamic>> items,
    required Function(int?) onChanged,
  }) {
    int? safeValue = value;
    if (safeValue != null && !items.any((item) => item['id'] == safeValue)) {
      safeValue = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black87)),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: safeValue,
          hint: Text(hintText, style: TextStyle(color: Colors.grey[500], fontSize: 14)),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.black)),
          ),
          items: items.map((item) {
            String displayText = item.containsKey('code')
                ? '${item['code']} - ${item['bank_name']}'
                : item['name'] ?? '';

            return DropdownMenuItem<int>(
              value: item['id'],
              child: Text(displayText, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _showImagePickerDialog() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Cập nhật ảnh đại diện',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.black),
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                Get.back();
                controller.pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.black),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Get.back();
                controller.pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}