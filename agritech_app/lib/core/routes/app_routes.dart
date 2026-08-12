import 'package:agritech_app/shared/views/update_profile_screen.dart';
import 'package:get/get.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/farmer/views/farmer_home_screen.dart';
import '../../features/company/views/company_home_screen.dart';
import '../../features/store/views/store_home_screen.dart';
import'../../features/auth/views/register_screen.dart';
import '../../features/farmer/views/field_registration_screen.dart';
import '../storage/local_storage.dart';
import '../../features/farmer/views/crop_detail_screen.dart';
import '../../../features/farmer/views/create_crop_screen.dart';
import '../../shared/views/profile_screen.dart';
import '../../../features/farmer/views/main_screen.dart';
class AppRoutes {
  static const main = '/main';
  static const login = '/login';
  static const farmerHome = '/farmer-home';
  static const companyHome = '/company-home';
  static const storeHome = '/store-home';
  static const register = '/register';
  static const fieldRegistration = '/field-registration';
  static const cropDetail = '/crop-detail';
  static const createCrop = '/create-crop';
  static const profile = '/profile';
  static const updateProfile = '/update-profile';


  static final routes = [
    GetPage(name: main, page: () => MainScreen()),
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: farmerHome, page: () => FarmerHomeScreen()),
    GetPage(name: companyHome, page: () => const CompanyHomeScreen()),
    GetPage(name: storeHome, page: () => const StoreHomeScreen()),
    GetPage(name: register, page: () => RegisterScreen()),
    GetPage(name: fieldRegistration, page: () => FieldRegistrationScreen()),
    GetPage(name: cropDetail, page: () => CropDetailScreen()),
    GetPage(name: createCrop, page: () => CreateCropScreen()),
    GetPage(name: profile, page: () => ProfileScreen()),
    GetPage(name: updateProfile, page: () => UpdateProfileScreen()),
  ];

  static String getInitialRoute() {
    final token = LocalStorage.getAccessToken();
    final role = LocalStorage.getRole();

    if (token != null && role != null) {
      if (role == 'farmer') return main;
      if (role == 'company') return companyHome;
      if (role == 'store') return storeHome;
    }
    return login;
  }
}