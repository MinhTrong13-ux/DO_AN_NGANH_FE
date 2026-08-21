import 'package:agritech_app/core/constants/api_constants.dart';
import 'package:agritech_app/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../shared/controllers/location_mixin.dart';

class EventController extends GetxController with LocationMixin {
  final Dio _dio = ApiClient.instance;

  @override
  Dio get dioClient => _dio;
  var isLoading = false.obs;
  var events = <Map<String, dynamic>>[].obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProvinces();
    fetchEvents();
    debounce(searchQuery, (_) => fetchEvents(), time: const Duration(milliseconds: 500));
  }
  Future<void> fetchEvents() async {
    try {
      isLoading.value = true;
      Map<String, dynamic> queryParams = {};
      if (searchQuery.value.isNotEmpty) queryParams['search'] = searchQuery.value;
      if (selectedProvinceId.value != null) queryParams['province'] = selectedProvinceId.value;
      if (selectedCommuneId.value != null) queryParams['commune'] = selectedCommuneId.value;

      final response = await _dio.get(ApiConstants.events, queryParameters: queryParams);

      if (response.statusCode == 200) {
        List<dynamic> rawData = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;

        events.value = rawData.map((item) {
          return {
            "id": item['id'],
            "organizer": item['company_name'] ?? 'Công ty nông nghiệp',
            "title": item['title'] ?? '',
            "content": item['content'] ?? '',
            "image_url": item['image'] ?? '',
            "province": item['province_name'] ?? '',
            "commune": item['commune_name'] ?? '',
            "time_display": formatEventTime(item['start_date'], item['end_date']),
            "status": item['status'] ?? 'SẮP DIỄN RA',
            "participants_count": item['participants_count'] ?? 0,
            "max_participants": item['max_participants'] ?? 0,
            "is_full": item['is_full'] ?? false,
            "is_joined": item['is_joined'] ?? false,
          };
        }).toList();
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể kết nối danh sách sự kiện');
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> joinEvent(int index, int eventId) async {
    try {
      final response = await _dio.post(ApiConstants.joinEvent(eventId));
      if (response.statusCode == 200) {
        bool isJoinedNow = response.data['is_joined'] ?? false;
        String message = response.data['message'] ?? '';
        var updatedEvent = Map<String, dynamic>.from(events[index]);
        int currentCount = updatedEvent['participants_count'] as int;
        int maxCount = updatedEvent['max_participants'] as int;
        updatedEvent['is_joined'] = isJoinedNow;
        if (isJoinedNow) {
          updatedEvent['participants_count'] = currentCount + 1;
        } else {
          updatedEvent['participants_count'] = (currentCount > 0) ? currentCount - 1 : 0;
        }
        int newCount = updatedEvent['participants_count'];
        if (maxCount > 0 && newCount >= maxCount) {
          updatedEvent['is_full'] = true;
        } else {
          updatedEvent['is_full'] = false;
        }
        events[index] = updatedEvent;
        Get.snackbar(
            'Thông báo',
            message,
            backgroundColor: isJoinedNow ? Colors.green : Colors.orange.shade700,
            colorText: Colors.white
        );
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Sự kiện đã hết chỗ hoặc xảy ra lỗi.');
    }
  }
  String formatEventTime(String? startIso, String? endIso) {
    if (startIso == null) return '';
    try {
      DateTime start = DateTime.parse(startIso).toLocal();
      String startDateStr = DateFormat('dd/MM/yyyy').format(start);
      String startTimeStr = DateFormat('HH:mm').format(start);

      if (endIso == null || endIso.isEmpty) {
        return '$startTimeStr $startDateStr';
      }
      DateTime end = DateTime.parse(endIso).toLocal();
      String endDateStr = DateFormat('dd/MM/yyyy').format(end);
      String endTimeStr = DateFormat('HH:mm').format(end);
      if (start.year == end.year && start.month == end.month && start.day == end.day) {
        return '$startTimeStr - $endTimeStr, $startDateStr';
      }
      else {
        return '$startTimeStr $startDateStr - $endTimeStr $endDateStr';
      }
    } catch (e) {
      return '';
    }
  }
  void applyLocationFilter() {
    fetchEvents();
    Get.back();
  }

  void resetLocationFilter() {
    selectedProvinceId.value = null;
    selectedCommuneId.value = null;
    communes.clear();
    fetchEvents();
    Get.back();
  }
  void onSearchChanged(String value) {
    searchQuery.value = value;
  }
}