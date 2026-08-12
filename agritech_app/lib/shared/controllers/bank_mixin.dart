import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';

mixin BankMixin on GetxController {
  var banks = <Map<String, dynamic>>[].obs;
  var selectedBankId = Rxn<int>();
  Dio get dioClient;
  Future<void> fetchBanks({int? initialBankId}) async {
    try {
      final response = await dioClient.get(ApiConstants.getBanks);

      if (response.statusCode == 200) {
        banks.assignAll(List<Map<String, dynamic>>.from(response.data));
        if (initialBankId != null) {
          final matchedBank = banks.firstWhere(
                (b) => b['id'] == initialBankId,
            orElse: () => <String, dynamic>{},
          );

          if (matchedBank.isNotEmpty) {
            selectedBankId.value = matchedBank['id'];
          }
        }
      }
    } catch (e) {
      print("Lỗi tải danh sách ngân hàng: $e");
      Get.snackbar(
        'Lỗi',
        'Không thể tải danh sách Ngân hàng',
        snackPosition: SnackPosition.TOP,
      );
    }
  }
  void onBankChanged(int? newBankId) {
    if (newBankId != null && newBankId != selectedBankId.value) {
      selectedBankId.value = newBankId;
    }
  }
}