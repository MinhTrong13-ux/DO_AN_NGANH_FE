import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../features/auth/controllers/field_registration_controller.dart';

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
        title: const Text(
          'Đăng ký ruộng mới',
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // --- THÔNG TIN RUỘNG ---
                      _buildSectionCard(
                        title: 'Thông tin ruộng',
                        icon: Icons.info_outline,
                        child: Column(
                          children: [
                            _buildLabel('Tên ruộng'),
                            _buildTextField(controller.fieldNameController, 'Nhập tên ruộng'),
                            const SizedBox(height: 16),
                            _buildLabel('Diện tích'),
                            _buildTextField(controller.areaController, 'Nhập diện tích', isNumber: true),
                            const SizedBox(height: 16),

                            // DROPDOWN ĐƠN VỊ (Kiểu String)
                            _buildDropdown<String>(
                              label: 'Đơn vị',
                              hint: 'Chọn đơn vị',
                              selectedValue: controller.selectedUnit,
                              items: controller.unitChoices,
                              onChanged: (value) => controller.selectedUnit.value = value,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- ĐỊA CHỈ ---
                      _buildSectionCard(
                        title: 'Địa chỉ',
                        icon: Icons.location_on_outlined,
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // DROPDOWN TỈNH (Kiểu int)
                                Expanded(
                                  child: _buildDropdown<int>(
                                    label: 'Tỉnh',
                                    hint: 'Chọn Tỉnh',
                                    selectedValue: controller.selectedProvinceId,
                                    items: controller.provinces,
                                    onChanged: (value) => controller.onProvinceChanged(value),
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // DROPDOWN XÃ (Kiểu int)
                                Expanded(
                                  child: _buildDropdown<int>(
                                    label: 'Xã',
                                    hint: 'Chọn Xã',
                                    selectedValue: controller.selectedCommuneId,
                                    items: controller.communes,
                                    onChanged: (value) => controller.selectedCommuneId.value = value,
                                  ),
                                ),
                              ],
                            ),
                            _buildLabel('Địa chỉ cụ thể'),
                            _buildTextField(controller.addressDetailController, 'Địa chỉ cụ thể'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // --- HÌNH ẢNH RUỘNG ---
                      _buildSectionCard(
                        title: 'Hình ảnh ruộng thực tế',
                        icon: Icons.image_outlined,
                        child: GestureDetector(
                          onTap: controller.pickImage,
                          child: Obx(() {
                            if (controller.selectedImage.value != null) {
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      controller.selectedImage.value!,
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: InkWell(
                                      onTap: controller.removeImage,
                                      child: const CircleAvatar(
                                        backgroundColor: Colors.white,
                                        radius: 14,
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.red,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
                                  const Text('Tải ảnh lên hoặc kéo thả vào đây', style: TextStyle(fontWeight: FontWeight.w500)),
                                  const SizedBox(height: 4),
                                  Text('Hỗ trợ JPG, PNG (Tối đa 5MB)', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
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

              // --- BOTTOM BUTTONS ---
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
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                            : const Text('Xác nhận đăng ký', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      )),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---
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
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
      ),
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

  // --- DROPDOWN NÂNG CẤP CHUẨN GENERIC ---
  Widget _buildDropdown<T>({
    required String label,
    required String hint,
    required Rxn<T> selectedValue,
    required List<dynamic> items,
    required Function(T?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
          const SizedBox(height: 6),
          Obx(() {
            T? currentVal = selectedValue.value;
            bool valueExists = items.any((item) => item['id'] == currentVal);
            T? safeValue = valueExists ? currentVal : null;

            return DropdownButtonFormField<T>(
              value: safeValue,
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  borderSide: const BorderSide(color: Colors.green, width: 2),
                ),
              ),
              hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
              items: items.isEmpty
                  ? []
                  : items.map((item) {
                return DropdownMenuItem<T>(
                  value: item['id'] as T?,
                  child: Text(
                    item['name']?.toString() ?? '',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                selectedValue.value = value;
                onChanged(value);
              },
            );
          }),
        ],
      ),
    );
  }
}