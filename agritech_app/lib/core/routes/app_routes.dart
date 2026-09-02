import 'package:agritech_app/features/company/views/company_main_screen.dart';
import 'package:agritech_app/features/company/views/event_postAndUpdate_screen.dart';
import 'package:agritech_app/features/store/views/store_main_screen.dart';
import 'package:agritech_app/shared/views/update_profile_screen.dart';
import 'package:get/get.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/company/views/manage_event_screen.dart';
import '../../features/farmer/views/cart_screen.dart';
import '../../features/farmer/views/chat_screen.dart';
import '../../features/farmer/views/checkout_screen.dart';
import '../../features/farmer/views/debt_detail_screen.dart';
import '../../features/farmer/views/event_screen.dart';
import '../../features/farmer/views/farmer_home_screen.dart';
import '../../features/company/views/company_home_screen.dart';
import '../../features/farmer/views/harvest_detail_screen.dart';
import '../../features/farmer/views/order_history_screen.dart';
import '../../features/farmer/views/store_screen.dart';
import '../../features/farmer/views/task_detail_screen.dart';
import '../../features/store/views/list_order_screen.dart';
import '../../features/store/views/products_postAndUpdate_screen.dart';
import '../../features/store/views/store_dashboard_screen.dart';
import '../../features/store/views/store_home_screen.dart';
import'../../features/auth/views/register_screen.dart';
import '../../features/farmer/views/field_registration_screen.dart';
import '../storage/local_storage.dart';
import '../../features/farmer/views/crop_detail_screen.dart';
import '../../../features/farmer/views/createAndUpdate_crop_screen.dart';
import '../../shared/views/profile_screen.dart';
import '../../../features/farmer/views/main_screen.dart';
import '../../features/farmer/views/daily_tasks_screen.dart';
import '../../features/company/views/participant_list_screen.dart';
class AppRoutes {
  //Share
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';
  static const updateProfile = '/update-profile';
  //Farmer
  static const main = '/main';
  static const farmerHome = '/farmer-home';
  static const companyHome = '/company-home';
  static const fieldRegistration = '/field-registration';
  static const cropDetail = '/crop-detail';
  static const createCrop = '/create-crop';
  static const dailyTasks = '/daily-tasks';
  static const taskDetail = '/task-detail';
  static const harvestDetail = '/harvest-detail';
  static const store = '/store';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const orderHistory = '/order-history';
  static const debtDetail = '/debt-detail';
  static const event = '/event';
  static const chat = '/chat';
  //Company
  static const companyMain = '/company-main';
  static const postEvent = '/post-event';
  static const eventDetail = '/event-detail';
  static const manageEvent = '/manage-event';

  //store
  static const storeMain = '/store-main';
  static const storeHome = '/store-home';
  static const postProduct = '/post-product';
  static const listOrderScreen = '/list-order';
  static const storeDashboard = '/store-dashboard';

  static final routes = [
    //Share
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: register, page: () => RegisterScreen()),
    GetPage(name: profile, page: () => ProfileScreen()),
    GetPage(name: updateProfile, page: () => UpdateProfileScreen()),
    //Farmer
    GetPage(name: main, page: () => MainScreen()),
    GetPage(name: farmerHome, page: () => FarmerHomeScreen()),
    GetPage(name: fieldRegistration, page: () => FieldRegistrationScreen()),
    GetPage(name: cropDetail, page: () => CropDetailScreen()),
    GetPage(name: createCrop, page: () => CreateCropScreen()),
    GetPage(name: dailyTasks, page: () => DailyTasksScreen()),
    GetPage(name: taskDetail, page: () => TaskDetailScreen()),
    GetPage(name: harvestDetail, page: () => HarvestDetailScreen()),
    GetPage(name: store, page: () => StoreScreen()),
    GetPage(name: cart, page: () => CartScreen()),
    GetPage(name: checkout, page: () => CheckoutScreen()),
    GetPage(name: orderHistory, page: () => OrderHistoryScreen()),
    GetPage(name: debtDetail, page: () => DebtDetailScreen()),
    GetPage(name: event, page: () => EventScreen()),
    GetPage(name: chat, page: () => ChatScreen()),

    //Store
    GetPage(name: storeMain, page: () => StoreMainScreen()),
    GetPage(name: storeHome, page: () =>ProductScreen()),
    GetPage(name: postProduct, page: () => ProductFormScreen()),
    GetPage(name: listOrderScreen, page: () => OrderScreen()),
    GetPage(name: storeDashboard, page: () => StoreDashboardScreen()),

    //Company
    GetPage(name: companyMain, page: () => CompanyMainScreen()),
    GetPage(name: companyHome, page: () => CompanyHomeScreen()),
    GetPage(name: postEvent, page: () => EventFormScreen()),
    GetPage(name: eventDetail, page: () => ParticipantListScreen()),
    GetPage(name: manageEvent, page: () => ManageEventScreen()),

];

  static String getInitialRoute() {
    final token = LocalStorage.getAccessToken();
    final role = LocalStorage.getRole();

    if (token != null && role != null) {
      if (role == 'farmer') return main;
      if (role == 'company') return companyMain;
      if (role == 'store') return storeMain;
    }
    return login;
  }
}