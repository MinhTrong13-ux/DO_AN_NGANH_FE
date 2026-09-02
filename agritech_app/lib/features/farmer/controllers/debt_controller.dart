import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class DebtController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var totalDebt = 0.0.obs;
  var isLoadingSummary = false.obs;
  var debtBalances = <Map<String, dynamic>>[].obs;
  var isLoadingBalances = false.obs;
  var debtTransactions = <Map<String, dynamic>>[].obs;
  var isLoadingTransactions = false.obs;
  var isSubmittingRepayment = false.obs;
  var currentRole = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCurrentRole();
    fetchTotalDebtSummary();
  }
  Future<void> loadCurrentRole() async {
    try {
      final response = await _dio.get(ApiConstants.getUserProfile);
      if (response.statusCode == 200) {
        final data = response.data;
        currentRole.value = data['role'];
      }
    } on DioException catch (e) {
      print("Lỗi tải vai trò người dùng: ${e.message}");
    }
  }
  Future<void> fetchTotalDebtSummary() async {
    try {
      isLoadingSummary.value = true;
      final response = await _dio.get(ApiConstants.getDebtSummary);
      if (response.statusCode == 200) {
        totalDebt.value = double.parse(response.data['total_debt'].toString());
      }
    } on DioException catch (e) {
      print("Lỗi tải tổng nợ: ${e.message}");
    } finally {
      isLoadingSummary.value = false;
    }
  }
  Future<void> fetchDebtBalances() async {
    try {
      isLoadingBalances.value = true;
      final response = await _dio.get(ApiConstants.debts);
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        debtBalances.value = data.map((e) => e as Map<String, dynamic>).toList();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách sổ nợ');
    } finally {
      isLoadingBalances.value = false;
    }
  }

  Future<void> fetchTransactions(int debtId) async {
    try {
      isLoadingTransactions.value = true;
      final response = await _dio.get(ApiConstants.getDebtTransactions(debtId));
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        debtTransactions.value = data.map((e) => e as Map<String, dynamic>).toList();
      }
    } on DioException catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải lịch sử giao dịch');
    } finally {
      isLoadingTransactions.value = false;
    }
  }
  Future<void> addRepayment(int debtId, double amount, {String? note}) async {
    try {
      isSubmittingRepayment.value = true;
      final response = await _dio.post(
        ApiConstants.postRepayment(debtId),
        data: {
          'amount': amount,
          'note': note ?? 'Nông dân thanh toán nợ',
          'type': 'DECREASE',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar('Thành công', 'Đã ghi nhận khoản trả nợ');
        await fetchTransactions(debtId);
        await fetchTotalDebtSummary();
        await fetchDebtBalances();
      }
    } on DioException catch (e) {
      print("Lỗi ghi nhận trả nợ: ${e.message}");
      Get.snackbar('Lỗi', 'Không thể ghi nhận khoản trả nợ');
    } finally {
      isSubmittingRepayment.value = false;
    }
  }
  String formatCurrency(dynamic amount) {
    if (amount == null) return '0';
    double val = double.tryParse(amount.toString()) ?? 0.0;
    final formatter = NumberFormat('#,###', 'vi_VN');
    return formatter.format(val);
  }
}