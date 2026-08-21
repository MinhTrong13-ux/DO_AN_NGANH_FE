import 'package:get/get.dart';

class MainController extends GetxController {
  var currentBottomNavIndex = 0.obs;

  void changeBottomNavIndex(int index) {
    currentBottomNavIndex.value = index;
  }
}