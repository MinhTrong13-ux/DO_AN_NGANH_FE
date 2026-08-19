import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class QrPaymentDialog extends StatelessWidget {
  final String qrUrl;
  final orderCode;
  final double amount;
  final VoidCallback onCheckPayment;

  const QrPaymentDialog({
    Key? key,
    required this.qrUrl,
    required this.orderCode,
    required this.amount,
    required this.onCheckPayment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Quét mã QR để thanh toán',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Image.network(qrUrl, height: 200, width: 200),
              const SizedBox(height: 15),
              _buildInfoRow("Số tiền", "${amount.toStringAsFixed(0)} đ"),
              _buildInfoRow("Nội dung", orderCode),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: onCheckPayment,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Tôi đã chuyển khoản',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              Get.snackbar("Đã copy", "$label: $value");
            },
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
