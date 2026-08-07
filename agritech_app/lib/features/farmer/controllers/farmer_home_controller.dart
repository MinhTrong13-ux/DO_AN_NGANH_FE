import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/routes/app_routes.dart';

class FarmerHomeController extends GetxController {
  var provinces = <Map<String, dynamic>>[].obs;
  var selectedProvince = Rxn<Map<String, dynamic>>();

  var weatherCity = 'Đang tải...'.obs;
  var temp = '--'.obs;
  var weatherDesc = 'Đang tải...'.obs;
  var humidity = '--'.obs;
  var rainChance = '--'.obs;
  var isLoadingWeather = false.obs;

  var fieldsList = <dynamic>[].obs;
  var cropsList = <dynamic>[].obs;
  var isLoadingData = false.obs;
  var searchQuery = ''.obs;

  var firstName = 'Nông dân'.obs;
  var lastName = ''.obs;
  var userAvatarUrl = ''.obs;
  var provinceId = 0.obs;
  int? userId ;
  var currentBottomNavIndex = 0.obs;

  String get fullName {
    if (lastName.value.isEmpty) return firstName.value;
    return '${lastName.value} ${firstName.value}'.trim();
  }


  final Dio dio = Dio();

  @override
  void onInit() {
    super.onInit();
    _setupDioHeader();
    _initUserData();
    fetchUserProfile();
    fetchProvincesAndInitWeather();
    fetchFields();
    fetchCrops();

    debounce(
      searchQuery,
          (String query) => fetchFields(keyword: query),
      time: const Duration(milliseconds: 500),
    );
  }


  void _setupDioHeader() {
    final token = LocalStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }
Future<void> _initUserData() async {
    _setupDioHeader();
    userId = LocalStorage.getUserId();
    if (userId != null) {
      fetchUserProfile();
    } else {
      print('Cảnh báo: Không tìm thấy userId trong LocalStorage!');
    }

    await fetchProvincesAndInitWeather();
    fetchFields();
    fetchCrops();
}
  Future<void> fetchUserProfile() async {
    if (userId == null) return;
    try {
      _setupDioHeader();
      final response = await dio.get(ApiConstants.getFarmerProfile(userId!));

      if (response.statusCode == 200) {
        final data = response.data;
        firstName.value = data['first_name'] ?? 'Nông dân';
        lastName.value = data['last_name'] ?? '';
        userAvatarUrl.value = data['avatar'] ?? data['image'] ?? '';
        provinceId.value = data['province'] ?? 0;
      }
    } catch (e) {
      print('Lỗi tải thông tin user từ API: $e');
    }
  }

  Future<void> fetchProvincesAndInitWeather() async {
    try {
      final response = await dio.get(ApiConstants.getProvinces);
      if (response.statusCode == 200) {
        final List dynamicList = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;

        provinces.assignAll(List<Map<String, dynamic>>.from(dynamicList));

        if (provinces.isNotEmpty) {
          final userProvince = provinces.firstWhere(
                  (p) => p['id'] == provinceId.value,
              orElse: () => provinces.first,
          );

          selectedProvince.value = userProvince;
          String provinceName = selectedProvince.value!['name'] ?? 'An Giang';
          fetchWeatherData(provinceName);
        }
      }
    } catch (e) {
      print('Lỗi tải tỉnh thành: $e');
      fetchWeatherData('An Giang');
    }
  }

  void onProvinceSelected(Map<String, dynamic>? newProvince) {
    if (newProvince != null) {
      selectedProvince.value = newProvince;
      String provinceName = newProvince['name'] ?? '';
      if (provinceName.isNotEmpty) {
        fetchWeatherData(provinceName);
      }
    }
  }

  final Map<String, String> provinceToCityMap = {
    'Đồng Tháp': 'Cao Lãnh',
    'Đắk Lắk': 'Buôn Ma Thuột',
    'Đắk Nông': 'Gia Nghĩa',
    'Lâm Đồng': 'Đà Lạt',
    'Bà Rịa - Vũng Tàu': 'Vũng Tàu',
    'Kiên Giang': 'Rạch Giá',
    'An Giang': 'Long Xuyên',
    'Bình Dương': 'Thủ Dầu Một',
  };

  Future<void> fetchWeatherData(String cityName) async {
    isLoadingWeather.value = true;
    try {
      const apiKey = 'ab1c86ddef787383378cf9991c893fa2';

      String rawName = cityName
          .replaceAll(RegExp(r'^(Tỉnh|Thành phố|TP\.)\s*', caseSensitive: false), '')
          .trim();

      String targetCity = provinceToCityMap[rawName] ?? rawName;

      String searchQuery = targetCity;


      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/forecast',
        queryParameters: {
          'q': searchQuery,
          'appid': apiKey,
          'units': 'metric',
          'lang': 'vi',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['list'] != null && (data['list'] as List).isNotEmpty) {
          final currentForecast = data['list'][0];

          weatherCity.value = rawName;

          final tempRaw = currentForecast['main']['temp'] ?? 0;
          temp.value = '${(tempRaw as num).round()}°C';

          weatherDesc.value = currentForecast['weather'][0]['description'] ?? '';
          humidity.value = '${currentForecast['main']['humidity']}%';

          final popRaw = currentForecast['pop'] ?? 0.0;
          rainChance.value = '${((popRaw as num) * 100).round()}%';
        }
      } else {
        _handleApiError(cityName);
      }
    } catch (e) {
      print('Lỗi gọi API Weather: $e');
      _handleApiError(cityName);
    } finally {
      isLoadingWeather.value = false;
    }
  }

  void _handleApiError(String cityName) {
    weatherCity.value = cityName;
    temp.value = '--°C';
    weatherDesc.value = 'Lỗi tải dữ liệu';
    humidity.value = '--%';
    rainChance.value = '--%';
  }

  Future<void> fetchFields({String keyword = ''}) async {
    isLoadingData.value = true;
    try {
      _setupDioHeader();
      String url = ApiConstants.getFields;
      if (keyword.isNotEmpty) {
        url += '?search=$keyword';
      }
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        fieldsList.assignAll(response.data);
      }
    } on DioException catch (e) {
      print('Lỗi tải danh sách ruộng: ${e.response?.data}');
    } finally {
      isLoadingData.value = false;
    }
  }

  Future<void> fetchCrops() async {
    try {
      _setupDioHeader();
      final response = await dio.get(ApiConstants.getCrops);

      if (response.statusCode == 200) {
        cropsList.assignAll(response.data);
      }
    } on DioException catch (e) {
      print('Lỗi tải danh sách mùa vụ: ${e.response?.data}');
    }
  }

  void goToCropDetail(dynamic field) {
    if (field == null) return;

    final fieldId = field['id'];
    final matchedCrop = cropsList.firstWhere(
          (crop) => crop['field'] == fieldId || crop['field_id'] == fieldId,
      orElse: () => null,
    );

    if (matchedCrop != null) {
      Get.toNamed(AppRoutes.cropDetail, arguments: matchedCrop);
    } else {
      Get.toNamed('/crop-detail', arguments: {'field': field});
    }
  }

  String getFormattedArea(dynamic field) {
    if (field == null) return '';
    final area = field['area'] ?? 0;
    final unitKey = field['unit']?.toString().toUpperCase() ?? '';

    String unitText = '';
    switch (unitKey) {
      case 'BIG':
        unitText = 'công tầm lớn';
        break;
      case 'SMALL':
        unitText = 'công tầm nhỏ';
        break;
      case 'HECTA':
        unitText = 'ha';
        break;
      default:
        unitText = unitKey.toLowerCase();
    }
    return '$area $unitText';
  }

  void goToProfile() {
    Get.toNamed('/profile');
  }

  void addField() async {
    await Get.toNamed(AppRoutes.fieldRegistration);
    fetchFields();
  }

  void editField(dynamic field) async {
    await Get.toNamed('/edit-field', arguments: field);
    fetchFields();
  }

  void deleteField(int id) {
    Get.defaultDialog(
      title: 'Xác nhận xóa',
      middleText: 'Bạn có chắc chắn muốn xóa ruộng này không?',
      textConfirm: 'Xóa',
      textCancel: 'Hủy',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        try {
          _setupDioHeader();
          final response = await dio.delete('${ApiConstants.getFields}$id/');
          if (response.statusCode == 200 || response.statusCode == 204) {
            fieldsList.removeWhere((item) => item['id'] == id);
            Get.snackbar('Thành công', 'Đã xóa ruộng khỏi hệ thống',
                backgroundColor: Colors.green, colorText: Colors.white);
          }
        } on DioException catch (e) {
          Get.snackbar('Lỗi', 'Không thể xóa ruộng này',
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      },
    );
  }

  void changeBottomNavIndex(int index) {
    currentBottomNavIndex.value = index;
    switch (index) {
      case 0:
        break;
      case 1:
        Get.toNamed('/supplies');
        break;
      case 2:
        Get.toNamed('/daily-tasks');
        break;
      case 3:
        Get.toNamed('/events');
        break;
    }
  }
}