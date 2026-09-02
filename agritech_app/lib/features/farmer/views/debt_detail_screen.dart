import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/debt_controller.dart';

class DebtDetailScreen extends StatelessWidget {
  DebtDetailScreen({Key? key}) : super(key: key);
  final DebtController controller = Get.find<DebtController>();
  final Color primaryGreen = const Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> debtBalance = Get.arguments ?? {};
    final int debtId = debtBalance['id'] ?? 0;
    final dynamic totalAmount = debtBalance['total_amount'] ?? 0;
    if (debtId != 0) {
      controller.fetchTransactions(debtId);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryGreen),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Chi tiết nợ',
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchTransactions(debtId),
        child: Column(
          children: [
            _buildHeaderCard(totalAmount),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lịch sử giao dịch',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingTransactions.value) {
                  return const Center(child: CircularProgressIndicator(color: Colors.green));
                }

                if (controller.debtTransactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          "Chưa có phát sinh giao dịch nào",
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: controller.debtTransactions.length,
                  itemBuilder: (context, index) {
                    final tx = controller.debtTransactions[index];
                    return _buildTransactionCard(tx);
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        if (controller.currentRole.value == 'store') {
          return FloatingActionButton.extended(
            onPressed: () => _showRepaymentPopup(context, debtId, controller),
            backgroundColor: Colors.green,
            icon: const Icon(Icons.price_check, color: Colors.white),
            label: const Text(
                'Nhận tiền trả nợ',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
            ),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  Widget _buildHeaderCard(dynamic totalAmount) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade700, Colors.orange.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng nợ hiện tại',
            style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            '${controller.formatCurrency(totalAmount)} đ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> tx) {
    final bool isIncrease = tx['transaction_type'] == 'INCREASE';
    final String displayType = tx['transaction_type_display'] ?? (isIncrease ? 'Mua nợ' : 'Trả nợ');
    final String amountFormatted = controller.formatCurrency(tx['amount']);
    final String note = tx['note'] ?? '';
    final String date = tx['created_at']?.toString().substring(0, 10) ?? '';
    final Color iconBgColor = isIncrease ? Colors.red.shade50 : Colors.green.shade50;
    final Color iconColor = isIncrease ? Colors.red.shade700 : Colors.green.shade700;
    final IconData icon = isIncrease ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      displayType,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      '${isIncrease ? '+' : '-'}$amountFormatted đ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isIncrease ? Colors.red.shade700 : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                if (date.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      note,
                      style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRepaymentPopup(BuildContext context, int debtId, DebtController controller) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController noteController = TextEditingController();

    Get.defaultDialog(
      title: 'Ghi nhận trả nợ',
      titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Số tiền (VNĐ)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Ghi chú (Tùy chọn)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.note_alt_outlined),
            ),
          ),
        ],
      ),
      confirm: Obx(() => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          minimumSize: const Size(100, 40),
        ),
        onPressed: controller.isSubmittingRepayment.value
            ? null
            : () async {
          final rawAmount = amountController.text.replaceAll(',', '');
          final amount = double.tryParse(rawAmount);

          if (amount != null && amount > 0) {
            await controller.addRepayment(
              debtId,
              amount,
              note: noteController.text.isNotEmpty ? noteController.text : null,
            );
            Get.back();
          } else {
            Get.snackbar('Lỗi', 'Vui lòng nhập số tiền hợp lệ lớn hơn 0');
          }
        },
        child: controller.isSubmittingRepayment.value
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        )
            : const Text('Xác nhận', style: TextStyle(color: Colors.white)),
      )),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
      ),
    );
  }
}