import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/routes/app_routes.dart';
import '../controllers/profile_controller.dart';
import '../../core/utils.dart';

class ProfileScreen extends StatelessWidget {
  final controller = Get.put(ProfileController());

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Hồ sơ',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          textAlign: TextAlign.left,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTopProfileCard(),
            const SizedBox(height: 16),
            _buildPersonalInfoCard(),
            const SizedBox(height: 16),
            _buildExtraInfoCard(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ElevatedButton.icon(
                  onPressed: () => AppUtils.showChangePassword(
                    isLoading: controller.isChangingPassword,
                    onSubmit: (oldPassword, newPassword) {
                      controller.changePassword(oldPassword, newPassword);
                    },
                  ),
                  label: const Text('Đổi mật khẩu',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  icon: const Icon(Icons.lock_outline, color: Colors.black, size: 18),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    elevation: 0,
                  ),
                )
              ],
            ),

            const Divider(color: Colors.grey, thickness: 1, height: 32),

            ElevatedButton.icon(
              onPressed: () => {Get.offAllNamed(AppRoutes.login)},
              label: const Text('Đăng xuất',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case 'company':
        return 'Doanh nghiệp';
      case 'store':
        return 'Cửa hàng';
      case 'farmer':
      default:
        return 'Nông dân';
    }
  }

  Widget _buildTopProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Obx(() {
            final avatarUrl = controller.userAvatarUrl.value;
            return CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[200],
              backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
              child: avatarUrl.isEmpty
                  ? const Icon(Icons.person, size: 40, color: Colors.grey)
                  : null,
            );
          }),
          const SizedBox(height: 12),

          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.fullName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (controller.isVerified.value) ...[
                const SizedBox(width: 4),
                const Icon(Icons.verified, color: Colors.blue, size: 20),
              ]
            ],
          )),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Obx(() => Text(
              _getRoleDisplayName(controller.currentRole.value),
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            )),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.updateProfile,
              icon: const Icon(Icons.edit, color: Colors.white, size: 18),
              label: const Text(
                'Chỉnh sửa thông tin',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                'Thông tin cá nhân',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Obx(() => _buildInfoField('Số điện thoại', controller.phoneNo.value.isNotEmpty ? controller.phoneNo.value : 'Chưa cập nhật')),
          Obx(() => _buildInfoField('Email', controller.email.value.isNotEmpty ? controller.email.value : 'Chưa cập nhật')),
          Obx(() => _buildInfoField('Tỉnh', controller.province.value != '' ? controller.province.value : 'Chưa cập nhật')),
          Obx(() => _buildInfoField('Xã', controller.commune.value != '' ? controller.commune.value : 'Chưa cập nhật')),
          Obx(() => _buildInfoField('Địa chỉ chi tiết', controller.addressDetail.value.isNotEmpty ? controller.addressDetail.value : 'Chưa cập nhật', isMultiLine: true)),
        ],
      ),
    );
  }

  Widget _buildExtraInfoCard() {
    return Obx(() {
      final role = controller.currentRole.value;
      if (role == 'farmer') return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.business_center_outlined, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  role == 'company' ? 'Thông tin Doanh nghiệp' : 'Thông tin Cửa hàng',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildInfoField('Mã số thuế', controller.taxCode.value.isNotEmpty ? controller.taxCode.value : 'Chưa cập nhật'),
            _buildInfoField('Mô tả', controller.description.value.isNotEmpty ? controller.description.value : 'Chưa cập nhật', isMultiLine: true),
            if (role == 'store') ...[
              const Divider(height: 32),
              const Text(
                'Thông tin thanh toán',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black54),
              ),
              const SizedBox(height: 12),

              _buildInfoField('Ngân hàng', controller.bankId.value.isNotEmpty ? controller.bankId.value : 'Chưa cập nhật'),
              _buildInfoField('Số tài khoản', controller.bankAccountNo.value.isNotEmpty ? controller.bankAccountNo.value : 'Chưa cập nhật'),
              _buildInfoField('Chủ tài khoản', controller.bankAccountName.value.isNotEmpty ? controller.bankAccountName.value : 'Chưa cập nhật'),
            ]
          ],
        ),
      );
    });
  }

  Widget _buildInfoField(String label, String value, {bool isMultiLine = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}