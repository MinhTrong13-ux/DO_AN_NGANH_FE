import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../views/event_postAndUpdate_screen.dart';
import 'event_postAndUpdate_controller.dart';

class CompanyHomeController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var isLoading = false.obs;
  var myEvents = <Map<String, dynamic>>[].obs;
  var isFetchingMore = false.obs;
  var hasNextPage = true.obs;
  int currentPage = 1;
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    fetchMyEvents(isRefresh: true);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (hasNextPage.value && !isFetchingMore.value && !isLoading.value) {
        fetchMyEvents(isRefresh: false);
      }
    }
  }

  Future<void> fetchMyEvents({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasNextPage.value = true;
    }

    if (!hasNextPage.value || isFetchingMore.value) return;

    try {
      if (isRefresh) {
        isLoading.value = true;
      } else {
        isFetchingMore.value = true;
      }
      Map<String, dynamic> queryParams = {'page': currentPage};
      final response = await _dio.get(ApiConstants.myEvents, queryParameters: queryParams);

      if (response.statusCode == 200) {
        List<dynamic> rawData = (response.data is Map && response.data.containsKey('results'))
            ? response.data['results']
            : response.data;

        final newEvents = rawData.map((item) {
          return {
            "id": item['id'],
            "title": item['title'] ?? '',
            "content": item['content'] ?? '',
            "image_url": item['image'] ?? '',
            "province": item['province_name'] ?? '',
            "commune": item['commune_name'] ?? '',
            "time_display": formatEventTime(item['start_date'], item['end_date']),
            "participants_count": item['participants_count'] ?? 0,
            "max_participants": item['max_participants'] ?? 100,
            "start_date": item['start_date'],
            "end_date": item['end_date'],
            "status": item['status'] ?? "Đang diễn ra"
          };
        }).toList();

        if (isRefresh) {
          myEvents.assignAll(newEvents);
        } else {
          final existingIds = myEvents.map((e) => e['id']).toSet();
          final itemsToAdd = newEvents.where((item) => !existingIds.contains(item['id'])).toList();
          myEvents.addAll(itemsToAdd);
        }
        if (response.data is Map && response.data['next'] != null) {
          currentPage++;
          hasNextPage.value = true;
        } else {
          hasNextPage.value = false;
        }
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách sự kiện của bạn.');
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }

  void goToUpdateEvent(Map<String, dynamic> event) async {
    if (Get.isRegistered<EventFormController>()) {
      Get.delete<EventFormController>();
    }
    var result = await Get.to(() => EventFormScreen(), arguments: {'event': event});
    if (result == true) {
      fetchMyEvents(isRefresh: true);
    }
  }

  void goToDeleteEvent(int eventId) async {
    try {
      var result = await _dio.delete(ApiConstants.deleteEvent(eventId));
      if(result.statusCode == 204) {
        fetchMyEvents(isRefresh: true);

        Get.snackbar(
          'Thành công',
          'Đã xóa sự kiện thành công',
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
        );
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể xóa sự kiện này.');
    }
  }

  void goToParticipantList(Map<String, dynamic> event) async {
    await Get.toNamed(AppRoutes.eventDetail, arguments: {'event': event});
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
      } else {
        return '$startTimeStr $startDateStr - $endTimeStr $endDateStr';
      }
    } catch (e) {
      return '';
    }
  }
}