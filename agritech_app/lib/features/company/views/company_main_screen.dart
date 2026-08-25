import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/company_main_controller.dart';
import '../../../shared/views/profile_screen.dart';
import 'company_home_screen.dart';
import 'event_postAndUpdate_screen.dart';
import 'manage_event_screen.dart';

class CompanyMainScreen extends StatelessWidget {
  final CompanyMainController controller = Get.put(CompanyMainController());

  final List<Widget> _pages = [
    CompanyHomeScreen(),
    EventFormScreen(),
    ManageEventScreen(),
    ProfileScreen(),

  ];

  CompanyMainScreen({super.key});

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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Tạo sự kiện'),
          BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'Quản lý'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      )),
    );
  }
}