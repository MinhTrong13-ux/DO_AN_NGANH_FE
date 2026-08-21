import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/event_potstAndUpdate_controller.dart';
import '../../../shared/views/custom_dropdown_field.dart';

class EventFormScreen extends StatelessWidget {
  EventFormScreen({super.key});

  final EventFormController controller = Get.put(EventFormController());
  final Color primaryGreen = const Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Obx(() => Text(
          controller.isUpdate.value ? 'Cập nhật sự kiện' : 'Đăng sự kiện mới',
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 18),
        )
        ),
        centerTitle: true,
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Ảnh bìa sự kiện'),
              GestureDetector(
                onTap: controller.pickImage,
                child: Obx(() {
                  Widget imageContent;
                  if (controller.selectedImage.value != null) {
                    imageContent = Image.file(controller.selectedImage.value!, fit: BoxFit.cover, width: double.infinity);
                  } else if (controller.existingImageUrl.value != null) {
                    imageContent = Image.network(controller.existingImageUrl.value!, fit: BoxFit.cover, width: double.infinity);
                  } else {
                    imageContent = Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_outlined, size: 40, color: Colors.grey[600]),
                        const SizedBox(height: 8),
                        Text('Nhấn để tải ảnh lên', style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(height: 4),
                        Text('(Định dạng: JPG, PNG. Tối đa 5MB)', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    );
                  }

                  return Container(
                    width: double.infinity,
                    height: 150,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[400]!),
                    ),
                    child: imageContent,
                  );
                }),
              ),
              const Divider(height: 32, thickness: 1),
              _buildLabel('Tên sự kiện'),
              TextField(
                controller: controller.titleController,
                decoration: _inputDecoration('Nhập tên sự kiện...'),
              ),
              const SizedBox(height: 16),

              _buildLabel('Nội dung'),
              TextField(
                controller: controller.contentController,
                maxLines: 5,
                decoration: _inputDecoration('Mô tả chi tiết về sự kiện...'),
              ),
              const Divider(height: 32, thickness: 1),

              Obx(() => CustomDropdownField<int>(
                label: 'Tỉnh',
                hintText: 'Chọn Tỉnh',
                value: controller.selectedProvinceId.value,
                items: controller.provinces.map((province) {
                  return DropdownMenuItem<int>(
                    value: province['id'] as int,
                    child: Text(province['name'] as String),
                  );
                }).toList(),
                onChanged: controller.onProvinceChanged,
              )),
              const SizedBox(height: 16),

              Obx(() => CustomDropdownField<int>(
                label: 'Xã',
                hintText: 'Chọn Xã',
                value: controller.selectedCommuneId.value,
                items: controller.communes.map((commune) {
                  return DropdownMenuItem<int>(
                    value: commune['id'] as int,
                    child: Text(commune['name'] as String),
                  );
                }).toList(),
                onChanged: (val) => controller.selectedCommuneId.value = val,
              )),
              Row(
                children: [
                  Expanded(child: _buildDateTimePicker('Ngày bắt đầu', true, true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDateTimePicker('Giờ bắt đầu', true, false)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildDateTimePicker('Ngày kết thúc', false, true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDateTimePicker('Giờ kết thúc', false, false)),
                ],
              ),
              const Divider(height: 32, thickness: 1),
              _buildLabel('Số lượng đăng ký tối đa'),
              TextField(
                controller: controller.maxParticipantsController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Nhập số lượng (Mặc định: 100)'),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: controller.submitForm,
                  icon: const Icon(Icons.upload, color: Colors.white, size: 20),
                  label: Obx(() => Text(
                      controller.isUpdate.value ? 'Cập nhật sự kiện' : 'Đăng sự kiện',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
                  )),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red[800]!),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Hủy', style: TextStyle(fontSize: 16, color: Colors.red[800], fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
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
        borderSide: BorderSide(color: primaryGreen),
      ),
    );
  }

  Widget _buildDateTimePicker(String label, bool isStart, bool isDate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        GestureDetector(
          onTap: () => isDate
              ? controller.selectDate(Get.context!, isStart)
              : controller.selectTime(Get.context!, isStart),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Obx(() {
                    String displayText = isDate ? 'dd/mm/yyyy' : '--:-- --';
                    if (isDate) {
                      final date = isStart ? controller.startDate.value : controller.endDate.value;
                      if (date != null) displayText = controller.dateFormat.format(date);
                    } else {
                      final time = isStart ? controller.startTime.value : controller.endTime.value;
                      if (time != null) displayText = time.format(Get.context!);
                    }
                    return Text(
                      displayText,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: (displayText.contains('-') || displayText.contains('y')) ? Colors.grey[500] : Colors.black87,
                        fontSize: 14,
                      ),
                    );
                  }),
                ),
                Icon(isDate ? Icons.calendar_today_outlined : Icons.access_time, size: 18, color: Colors.grey[600]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}