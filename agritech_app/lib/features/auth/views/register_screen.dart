import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/controllers/register_controller.dart';

class RegisterScreen extends StatelessWidget {
  final RegisterController controller = Get.put(RegisterController());

  RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Obx(
              () => controller.currentStep.value == 2
              ? IconButton(
            onPressed: controller.previousStep,
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          )
              : const BackButton(color: Colors.green),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: controller.currentStep.value == 1
                ? _buildStep1()
                : _buildStep2(),
          );
        }),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đăng ký tài khoản',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tham gia cộng đồng Nông Nghiệp Số ngay bây giờ',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        const Text('Bạn là ai?', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 10),
        _buildRoleSelection(
          'farmer',
          'Nông dân',
          'Quản lý ruộng vườn và canh tác.',
          Icons.agriculture,
        ),
        _buildRoleSelection(
          'store',
          'Cửa hàng vật tư',
          'Cung cấp vật tư nông nghiệp.',
          Icons.store,
        ),
        _buildRoleSelection(
          'company',
          'Doanh nghiệp',
          'Tổ chức sự kiện và hội thảo.',
          Icons.business,
        ),

        const SizedBox(height: 20),
        _buildTextField(
          controller.phoneController,
          'Số điện thoại',
          'Nhập số điện thoại',
          isNumber: true,
        ),
        _buildTextField(
          controller.passwordController,
          'Mật khẩu',
          'Tạo mật khẩu',
          isPassword: true,
        ),

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: controller.nextStep,
            child: const Text(
              'Tiếp tục',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    final role = controller.selectedRole.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thông tin chi tiết',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hoàn tất thông tin để bắt đầu sử dụng.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              flex: 1,
              child: _buildTextField(
                controller.lastNameController,
                'Họ',
                'VD: Danh',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _buildTextField(
                controller.firstNameController,
                'Tên đệm và tên',
                'VD: Minh Trọng',
              ),
            ),
          ],
        ),

        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                'Tỉnh',
                'Chọn Tỉnh',
                controller.selectedProvinceId,
                controller.provinces,
                onChanged: (value) {
                  controller.onProvinceChanged(value);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDropdown(
                'Xã',
                'Chọn Xã',
                controller.selectedCommuneId,
                controller.communes,
                onChanged: (value) {
                  controller.selectedCommuneId.value = value;
                },
              ),
            ),
          ],
        ),

        _buildTextField(
          controller.addressDetailController,
          'Địa chỉ cụ thể',
          'Số nhà, tên đường...',
        ),

        if (role == 'company' || role == 'store') ...[
          const Divider(height: 40, thickness: 1),
          Text(
            role == 'company' ? 'Thông tin doanh nghiệp' : 'Thông tin cửa hàng',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildTextField(
            controller.taxCodeController,
            'Mã số thuế',
            'Nhập mã số thuế',
          ),
          _buildTextField(
            controller.descriptionController,
            'Mô tả',
            'Giới thiệu ngắn gọn...',
            maxLines: 3,
          ),
        ],

        if (role == 'store') ...[
          const Divider(height: 40, thickness: 1),
          const Text(
            'Thông tin ngân hàng',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          _buildDropdown(
            'Ngân hàng',
            'Chọn ngân hàng',
            controller.selectedBankId,
            controller.banks,
            onChanged: (value) {
              controller.onBankChanged(value);
            },
          ),

          _buildTextField(
            controller.bankAccountNoController,
            'Số tài khoản',
            'Nhập số tài khoản',
            isNumber: true,
          ),
          _buildTextField(
            controller.bankAccountNameController,
            'Tên chủ tài khoản',
            'VIẾT HOA KHÔNG DẤU',
          ),
        ],

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: controller.isLoading.value
                ? null
                : controller.submitRegister,
            child: controller.isLoading.value
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
              'Hoàn tất Đăng ký',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSelection(
      String id,
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Obx(() {
      final isSelected = controller.selectedRole.value == id;
      return GestureDetector(
        onTap: () => controller.selectedRole.value = id,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green[50] : Colors.white,
            border: Border.all(
              color: isSelected ? Colors.green : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Colors.green),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTextField(
      TextEditingController txtController,
      String label,
      String hint, {
        bool isPassword = false,
        bool isNumber = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(
            controller: txtController,
            obscureText: isPassword,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400]),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
      String label,
      String hint,
      Rxn<int> selectedValue,
      RxList<Map<String, dynamic>> items, {
        required Function(int?) onChanged,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Obx(() {
            int? safeValue = selectedValue.value;
            if (safeValue != null && !items.any((item) => item['id'] == safeValue)) {
              safeValue = null;
            }

            return DropdownButtonFormField<int>(
              value: safeValue,
              isExpanded: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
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
              hint: Text(hint, style: TextStyle(color: Colors.grey[400])),
              items: items.isEmpty
                  ? []
                  : items.map((item) {
                String displayText = item.containsKey('code')
                    ? '${item['code']} - ${item['bank_name']}'
                    : item['name'] ?? '';

                return DropdownMenuItem<int>(
                  value: item['id'] as int,
                  child: Text(
                    displayText,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            );
          }),
        ],
      ),
    );
  }
}