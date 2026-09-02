import 'package:agritech_app/features/store/views/products_postAndUpdate_screen.dart';
import 'package:agritech_app/features/store/views/store_dashboard_screen.dart';
import 'package:agritech_app/features/store/views/store_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/store_main_controller.dart';
import '../../../shared/views/profile_screen.dart';
import 'list_order_screen.dart';


class StoreMainScreen extends StatelessWidget {
  final StoreMainController controller = Get.put(StoreMainController());

  final List<Widget> _pages = [
    StoreDashboardScreen(),
    ProductScreen(),
    OrderScreen(),
    ProfileScreen(),

  ];

  StoreMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => IndexedStack(
        index: controller.currentBottomNavIndex.value,
        children: _pages,
      )),

      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.currentBottomNavIndex.value,
        onTap: controller.changeBottomNavIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green[800],
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Tổng quan'),
          BottomNavigationBarItem(icon: Icon(Icons.add_shopping_cart_outlined), label: 'Sản phẩm'),
          BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'Quản lý'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      )),
    );
  }
}