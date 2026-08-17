import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils.dart';
import '../controllers/harvest_detail_controller.dart';

class HarvestDetailScreen extends StatelessWidget {
  final controller = Get.put(HarvestDetailController());

  HarvestDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Chi tiết thu hoạch',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.green),
            onPressed: () => _showEditHarvestDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }

        if (controller.harvestData.isEmpty) {
          return const Center(child: Text('Không có dữ liệu thu hoạch.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildMetricsRow(),
              const SizedBox(height: 16),
              _buildTotalRevenueCard(),
              const SizedBox(height: 16),
              _buildNetProfitCard(),
              const SizedBox(height: 16),
              _buildCostAnalysisCard(context),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
      bottomNavigationBar: _buildBottomButton(context),
    );
  }


  Widget _buildMetricsRow() {
    final data = controller.harvestData;
    double yieldKg = double.tryParse(data['yield_kg']?.toString() ?? '0') ?? 0.0;
    String displayYieldInTons = (yieldKg / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            icon: Icons.inventory_2_outlined,
            label: 'Khối lượng',
            value: displayYieldInTons,
            unit: 'Tấn',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildInfoCard(
            icon: Icons.sell_outlined,
            label: 'Giá bán',
            value: controller.currencyFormatter.format(
                double.tryParse(data['selling_price']?.toString() ?? '0') ?? 0
            ),
            unit: 'đ/kg',
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({required IconData icon, required String label, required String value, required String unit}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey[700]),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3.0),
                child: Text(unit, style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet_outlined, size: 16, color: Colors.grey[700]),
                  const SizedBox(width: 6),
                  Text('Tổng doanh thu', style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                controller.formattedTotalRevenue,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
            child: Icon(Icons.trending_up, color: Colors.green[700], size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildNetProfitCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF388E3C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.monetization_on_outlined, size: 16, color: Colors.white70),
                  const SizedBox(width: 6),
                  Text('LỢI NHUẬN RÒNG', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    controller.compactNetProfit,
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'VNĐ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.9)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Chính xác: ${controller.formattedNetProfit}',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.green[900]?.withOpacity(0.4), shape: BoxShape.circle),
            child: const Icon(Icons.star_border, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildCostAnalysisCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Phân tích chi phí', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      _showExpenseFormDialog(context, expense: null);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: Text(
                          '+ Thêm',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green[700])
                      ),
                    ),
                  ),
                  Container(width: 1, height: 14, color: Colors.grey[400], margin: const EdgeInsets.symmetric(horizontal: 4)),
                  InkWell(
                    onTap: () {
                      controller.fetchExpenses();
                      _showExpenseBottomSheet(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: Text(
                          'Chi tiết',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue[700])
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Tổng chi: ${controller.formattedTotalCost}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 20),
          _buildCostBarItem(Icons.science_outlined, Colors.brown[600]!, 'Phân bón', controller.getFormattedCost('fertilizer'), controller.getCostPercentage('fertilizer')),
          _buildCostBarItem(Icons.bug_report_outlined, Colors.red[700]!, 'Thuốc trừ sâu', controller.getFormattedCost('pesticide'), controller.getCostPercentage('pesticide')),
          _buildCostBarItem(Icons.eco_outlined, Colors.green[700]!, 'Lúa giống', controller.getFormattedCost('seed'), controller.getCostPercentage('seed')),
          _buildCostBarItem(Icons.people_outline, Colors.orange[600]!, 'Nhân công', controller.getFormattedCost('salary'), controller.getCostPercentage('salary')),
          _buildCostBarItem(Icons.flight_takeoff_outlined, Colors.blue[600]!, 'Thuê máy bay', controller.getFormattedCost('drone'), controller.getCostPercentage('drone')),
          _buildCostBarItem(Icons.more_horiz_outlined, Colors.grey[600]!, 'Chi phí khác', controller.getFormattedCost('other'), controller.getCostPercentage('other')),
        ],
      ),
    );
  }

  Widget _buildCostBarItem(IconData icon, Color color, String label, String amount, double percentage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
              Text(amount, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[200],
              color: color,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBottomButton(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _showEditHarvestDialog(context),
              icon: const Icon(Icons.edit_note, color: Colors.white),
              label: const Text(
                'Cập nhật thu hoạch',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                elevation: 0,
              ),
            ),
          ),
        ),
      );
    });
  }
  void _showEditHarvestDialog(BuildContext context) {
    final data = controller.harvestData;
    double oldYieldKg = double.tryParse(data['yield_kg']?.toString() ?? '0') ?? 0.0;
    String oldYieldTons = (oldYieldKg / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    String oldPrice = data['selling_price']?.toString() ?? '';
    final quantityController = TextEditingController(text: oldYieldTons);
    final priceController = TextEditingController(text: double.tryParse(oldPrice)?.toStringAsFixed(0) ?? oldPrice);
    DateTime selectedDate = DateTime.tryParse(data['actual_harvest_date'] ?? '') ?? DateTime.now();
    Get.dialog(
      StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Sửa thông tin thu hoạch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                          builder: (context, child) => Theme(
                            data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: Colors.green[700]!)),
                            child: child!,
                          ),
                        );
                        if (pickedDate != null) setState(() => selectedDate = pickedDate);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey[400]!), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Ngày: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(fontSize: 16)),
                            Icon(Icons.calendar_today, color: Colors.green[700], size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: quantityController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Khối lượng (Tấn)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Giá bán (đ/kg)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Hủy', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (quantityController.text.isEmpty || priceController.text.isEmpty) {
                      Get.snackbar('Lỗi', 'Vui lòng nhập đầy đủ thông tin');
                      return;
                    }
                    String formattedDate = AppUtils.formatDate(selectedDate,pattern: 'yyyy-MM-dd');
                    double yieldTons = double.tryParse(quantityController.text) ?? 0;
                    double price = double.tryParse(priceController.text) ?? 0;

                    controller.updateHarvestData(
                        newYield: yieldTons * 1000,
                        newPrice: price,
                        newDate: formattedDate
                    );
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: const Text('Cập nhật', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
      ),
    );
  }
  void _showExpenseFormDialog(BuildContext context, {Map<String, dynamic>? expense}) {
    final isEdit = expense != null;
    String selectedCategory = isEdit ? expense['category'] : 'FERTILIZER';
    final amountController = TextEditingController(
      text: isEdit ? double.tryParse(expense['amount']?.toString() ?? '0')?.toStringAsFixed(0) : '',
    );
    final noteController = TextEditingController(text: isEdit ? expense['note'] : '');
    final categories = [
      {'id': 'FERTILIZER', 'name': 'Phân bón'},
      {'id': 'PESTICIDE', 'name': 'Thuốc trừ sâu'},
      {'id': 'SEED', 'name': 'Lúa giống'},
      {'id': 'SALARY', 'name': 'Tiền mướn nhân công'},
      {'id': 'DRONE', 'name': 'Thuê máy bay'},
      {'id': 'OTHER', 'name': 'Chi phí khác'},
    ];

    Get.dialog(
      StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(isEdit ? 'Sửa chi phí' : 'Thêm chi phí', style: const TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Loại chi phí',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      items: categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat['id'],
                          child: Text(cat['name']!),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedCategory = value!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Số tiền (VNĐ)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Ghi chú (Tùy chọn)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (amountController.text.isEmpty) {
                      Get.snackbar('Lỗi', 'Vui lòng nhập số tiền');
                      return;
                    }

                    final data = {
                      'category': selectedCategory,
                      'amount': double.tryParse(amountController.text) ?? 0,
                      'note': noteController.text,
                    };

                    if (isEdit) {
                      controller.editExpense(expense['id'], data);
                    } else {
                      controller.createExpense(data);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                  child: Text(isEdit ? 'Cập nhật' : 'Thêm mới', style: const TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
      ),
    );
  }
  void _showExpenseBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[350],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const Text(
                    'Chi Tiết Chi Phí',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Obx(() {
                      if (controller.isExpensesLoading.value) {
                        return const Center(child: CircularProgressIndicator(color: Colors.green));
                      }

                      if (controller.expenses.isEmpty) {
                        return const Center(child: Text('Chưa có dữ liệu chi phí.'));
                      }

                      return ListView.separated(
                        controller: scrollController,
                        itemCount: controller.expenses.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final expense = controller.expenses[index];
                          final categoryCode = expense['category'] ?? 'OTHER';

                          return Dismissible(
                            key: Key(expense['id'].toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.red[600],
                              child: const Icon(Icons.delete_outline, color: Colors.white),
                            ),
                            confirmDismiss: (direction) async {
                              return await Get.dialog<bool>(
                                AlertDialog(
                                  title: const Text('Xác nhận xóa', style: TextStyle(fontWeight: FontWeight.bold)),
                                  content: const Text('Bạn có chắc chắn muốn xóa khoản chi phí này không?'),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Get.back(result: false),
                                      child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      onPressed: () => Get.back(result: true),
                                      child: const Text('Xóa', style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) {
                              controller.removeExpense(expense['id']);
                            },
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: Colors.green[50],
                                child: Icon(controller.getExpenseIcon(categoryCode), color: Colors.green[700]),
                              ),
                              title: Text(
                                controller.getExpenseCategoryName(categoryCode),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              subtitle: Text(
                                expense['note']?.toString().isNotEmpty == true ? expense['note'] : 'Không có ghi chú',
                                style: TextStyle(color: Colors.grey[600], fontSize: 13),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${controller.currencyFormatter.format(double.tryParse(expense['amount']?.toString() ?? '0') ?? 0)} đ',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 14),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () {
                                      Get.back();
                                      _showExpenseFormDialog(context, expense: expense);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                                      child: Icon(Icons.edit, color: Colors.blue[700], size: 18),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}