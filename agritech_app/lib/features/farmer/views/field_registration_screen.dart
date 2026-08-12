import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/field_registrationAndUpdate_controller.dart';
import '../../../shared/views/custom_dropdown_field.dart';

class FieldRegistrationScreen extends StatelessWidget {
  final controller = Get.put(FieldRegistrationController());

  FieldRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: const BackButton(color: Colors.green),
        title: Obx(() => Text(
          controller.isUpdate.value ? 'Cập nhật thông tin ruộng' : 'Đăng ký ruộng mới',
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        )),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isFetchingData.value) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }

          return Form(
            key: controller.formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildSectionCard(
                          title: 'Thông tin ruộng',
                          icon: Icons.info_outline,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Tên ruộng'),
                              _buildTextField(controller.fieldNameController, 'Nhập tên ruộng'),
                              const SizedBox(height: 16),
                              _buildLabel('Diện tích'),
                              _buildTextField(controller.areaController, 'Nhập diện tích', isNumber: true),
                              const SizedBox(height: 16),
                              Obx(() => CustomDropdownField<String>(
                                label: 'Đơn vị',
                                hintText: 'Chọn đơn vị',
                                value: controller.selectedUnit.value,
                                items: controller.unitChoices.map((u) {
                                  return DropdownMenuItem<String>(
                                    value: u['id'] as String,
                                    child: Text(u['name'] ?? ''),
                                  );
                                }).toList(),
                                onChanged: (value) => controller.selectedUnit.value = value,
                              )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionCard(
                          title: 'Địa chỉ',
                          icon: Icons.location_on_outlined,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Obx(() => CustomDropdownField<int>(
                                      label: 'Tỉnh',
                                      hintText: 'Chọn Tỉnh',
                                      value: controller.selectedProvinceId.value,
                                      items: controller.provinces.map((p) {
                                        return DropdownMenuItem<int>(
                                          value: p['id'] as int,
                                          child: Text(p['name'] ?? '', overflow: TextOverflow.ellipsis),
                                        );
                                      }).toList(),
                                      onChanged: controller.onProvinceChanged,
                                    )),
                                  ),
                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Obx(() => CustomDropdownField<int>(
                                      label: 'Xã',
                                      hintText: 'Chọn Xã',
                                      value: controller.selectedCommuneId.value,
                                      items: controller.communes.map((c) {
                                        return DropdownMenuItem<int>(
                                          value: c['id'] as int,
                                          child: Text(c['name'] ?? '', overflow: TextOverflow.ellipsis),
                                        );
                                      }).toList(),
                                      onChanged: (value) => controller.selectedCommuneId.value = value,
                                    )),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildLabel('Địa chỉ cụ thể'),
                              _buildTextField(controller.addressDetailController, 'Địa chỉ cụ thể'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildSectionCard(
                          title: 'Hình ảnh ruộng thực tế',
                          icon: Icons.image_outlined,
                          child: GestureDetector(
                            onTap: controller.pickImage,
                            child: Obx(() {
                              if (controller.selectedImage.value != null) {
                                return _buildImagePreview(
                                  imageWidget: Image.file(
                                    controller.selectedImage.value!,
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                );
                              }
                              else if (controller.existingImageUrl.value.isNotEmpty) {
                                return _buildImagePreview(
                                  imageWidget: Image.network(
                                    controller.existingImageUrl.value,
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                    ),
                                  ),
                                );
                              }

                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 30),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!, width: 2),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: Colors.green[800],
                                      child: const Icon(Icons.upload_file, color: Colors.white),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text('Tải ảnh lên hoặc chọn từ thư viện',
                                        style: TextStyle(fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 4),
                                    Text('Hỗ trợ JPG, PNG (Tối đa 5MB)',
                                        style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey[400]!),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text('Hủy bỏ', style: TextStyle(color: Colors.black87, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: Obx(() => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[800],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: controller.isLoading.value ? null : controller.submitField,
                          child: controller.isLoading.value
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                              : Text(
                            controller.isUpdate.value ? 'Lưu thay đổi' : 'Xác nhận đăng ký',
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        )),
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildImagePreview({required Widget imageWidget}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageWidget,
        ),
        Positioned(
          top: 8,
          right: 8,
          child: InkWell(
            onTap: controller.removeImage,
            child: const CircleAvatar(
              backgroundColor: Colors.white,
              radius: 14,
              child: Icon(Icons.close, color: Colors.red, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.green[800], size: 22),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
    );
  }

  Widget _buildTextField(TextEditingController txtController, String hint, {bool isNumber = false}) {
    return TextFormField(
      controller: txtController,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (value) => (value == null || value.isEmpty) ? 'Vui lòng nhập trường này' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.green)),
      ),
    );
  }
}