import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../../core/constants/api_constants.dart';

mixin LocationMixin on GetxController {
  var provinces = <Map<String, dynamic>>[].obs;
  var communes = <Map<String, dynamic>>[].obs;
  var selectedProvinceId = Rxn<int>();
  var selectedCommuneId = Rxn<int>();

  dio.Dio get dioClient;

  Future<void> fetchProvinces({
    int? initialProvinceId,
    String? initialProvinceName,
    int? initialCommuneId,
    String? initialCommuneName
  }) async {
    try {
      final response = await dioClient.get(ApiConstants.getProvinces);
      if (response.statusCode == 200) {
        final List dynamicList = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;
        final parsedData = dynamicList.map<Map<String, dynamic>>((item) {
          return {
            'id': int.tryParse(item['id']?.toString() ?? '0') ?? 0,
            'name': item['name']?.toString() ?? '',
          };
        }).toList();

        provinces.assignAll(parsedData);
        Map<String, dynamic> matchedProvince = {};

        if (initialProvinceId != null) {
          matchedProvince = provinces.firstWhere(
                (p) => p['id'] == initialProvinceId,
            orElse: () => <String, dynamic>{},
          );
        } else if (initialProvinceName != null && initialProvinceName.isNotEmpty) {
          matchedProvince = provinces.firstWhere(
                (p) => p['name'].toString().toLowerCase().trim() == initialProvinceName.toLowerCase().trim(),
            orElse: () => <String, dynamic>{},
          );
        }
        if (matchedProvince.isNotEmpty) {
          selectedProvinceId.value = matchedProvince['id'];
          await fetchCommunes(
            matchedProvince['id'],
            initialCommuneId: initialCommuneId,
            initialCommuneName: initialCommuneName,
          );
        }
      }
    } catch (e) {
      print("Lỗi tải tỉnh: $e");
    }
  }
  Future<void> fetchCommunes(int provinceId, {int? initialCommuneId, String? initialCommuneName}) async {
    communes.clear();
    selectedCommuneId.value = null;
    try {
      final response = await dioClient.get('${ApiConstants.getCommunes}?province_id=$provinceId');
      if (response.statusCode == 200) {
        final List dynamicList = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;
        final parsedData = dynamicList.map<Map<String, dynamic>>((item) {
          return {
            'id': int.tryParse(item['id']?.toString() ?? '0') ?? 0,
            'name': item['name']?.toString() ?? '',
          };
        }).toList();

        communes.assignAll(parsedData);
        Map<String, dynamic> matchedCommune = {};
        if (initialCommuneId != null) {
          matchedCommune = communes.firstWhere(
                (c) => c['id'] == initialCommuneId,
            orElse: () => <String, dynamic>{},
          );
        } else if (initialCommuneName != null && initialCommuneName.isNotEmpty) {
          matchedCommune = communes.firstWhere(
                (c) => c['name'].toString().toLowerCase().trim() == initialCommuneName.toLowerCase().trim(),
            orElse: () => <String, dynamic>{},
          );
        }

        if (matchedCommune.isNotEmpty) {
          selectedCommuneId.value = matchedCommune['id'];
        }
      }
    } catch (e) {
      print("Lỗi tải xã: $e");
    }
  }

  void onProvinceChanged(int? provinceId) {
    selectedProvinceId.value = provinceId;
    selectedCommuneId.value = null;
    communes.clear();

    if (provinceId != null) {
      fetchCommunes(provinceId);
    }
  }
}