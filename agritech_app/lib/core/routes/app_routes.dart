import 'package:get/get.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/farmer/views/farmer_home_screen.dart';
import '../../features/company/views/company_home_screen.dart';
import '../../features/store/views/store_home_screen.dart';
import'../../features/auth/views/register_screen.dart';
import '../storage/local_storage.dart';

class AppRoutes {
  static const login = '/login';
  static const farmerHome = '/farmer-home';
  static const companyHome = '/company-home';
  static const storeHome = '/store-home';
  static const register = '/register';

  static final routes = [
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: farmerHome, page: () => const FarmerHomeScreen()),
    GetPage(name: companyHome, page: () => const CompanyHomeScreen()),
    GetPage(name: storeHome, page: () => const StoreHomeScreen()),
    GetPage(name: register, page: () => RegisterScreen()),
  ];

  static String getInitialRoute() {
    final token = LocalStorage.getAccessToken();
    final role = LocalStorage.getRole();

    if (token != null && role != null) {
      if (role == 'farmer') return farmerHome;
      if (role == 'company') return companyHome;
      if (role == 'store') return storeHome;
    }
    return login;
  }
}