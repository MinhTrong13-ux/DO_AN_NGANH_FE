import 'package:get/get.dart';

class StoreMainController extends GetxController {
  var currentBottomNavIndex = 0.obs;

  void changeBottomNavIndex(int index) {
    currentBottomNavIndex.value = index;
  }
}