import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_controller.dart';


import '../views/farmer_home_screen.dart';
//import 'supplies_screen.dart';
//import 'daily_tasks_screen.dart';
import '../../../shared/views/profile_screen.dart';

class MainScreen extends StatelessWidget {
  final MainController controller = Get.put(MainController());

  // Danh sách các màn hình tương ứng với các tab
  final List<Widget> _pages = [
    FarmerHomeScreen(),        // Index 0
    //const SuppliesScreen(),    // Index 1
    //const DailyTasksScreen(),  // Index 2
    ProfileScreen(),           // Index 3
  ];

  MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌟 Dùng IndexedStack để giữ nguyên trạng thái (không bị load lại khi chuyển tab)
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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Vật tư'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Công việc'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      )),
    );
  }
}