import 'package:get/get.dart';

class CompanyMainController extends GetxController {
  var currentBottomNavIndex = 0.obs;

  void changeBottomNavIndex(int index) {
    currentBottomNavIndex.value = index;
  }
}