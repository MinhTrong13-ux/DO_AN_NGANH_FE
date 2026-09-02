import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddExpenseBottomSheet extends StatefulWidget {
  final Function(String categoryCode, double amount, String note) onSubmit;
  final RxBool isLoading;

  const AddExpenseBottomSheet({
    super.key,
    required this.onSubmit,
    required this.isLoading,
  });

  @override
  State<AddExpenseBottomSheet> createState() => _AddExpenseBottomSheetState();
}

class _AddExpenseBottomSheetState extends State<AddExpenseBottomSheet> {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  String selectedCategory = 'FERTILIZER';

  final Map<String, String> expenseCategories = {
    'FERTILIZER': 'Phân bón',
    'PESTICIDE': 'Thuốc bảo vệ thực vật',
    'SALARY': 'Nhân công',
    'SEED': 'Giống cây trồng',
    'DRONE': 'Thuê máy bay',
    'OTHER': 'Chi phí khác',
  };

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amountText = amountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText) ?? 0.0;

    if (amount <= 0) {
      Get.snackbar('Lỗi', 'Vui lòng nhập số tiền hợp lệ');
      return;
    }

    widget.onSubmit(selectedCategory, amount, noteController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Thêm chi phí mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Loại chi phí',
                  border: OutlineInputBorder(),
                ),
                items: expenseCategories.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => selectedCategory = value);
                },
              ),
              const SizedBox(height: 12),

              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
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
                  labelText: 'Ghi chú (Không bắt buộc)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: Obx(() => ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                  onPressed: widget.isLoading.value ? null : _submit,
                  child: widget.isLoading.value
                      ? const SizedBox(
                      height: 24, width: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  )
                      : const Text('Lưu chi phí', style: TextStyle(color: Colors.white, fontSize: 16)),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}