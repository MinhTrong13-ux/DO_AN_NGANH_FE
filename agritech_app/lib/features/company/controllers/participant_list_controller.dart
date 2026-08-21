import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';

class ParticipantListController extends GetxController {
  final Dio _dio = ApiClient.instance;
  var eventData = {}.obs;
  var isLoading = false.obs;
  var participants = <Map<String, dynamic>>[].obs;
  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments['event'] != null) {
      eventData.value = Get.arguments['event'];
      print('$eventData');
      fetchParticipants(eventData['id']);
    }
  }

  Future<void> fetchParticipants(int eventId) async {
    try {
      isLoading.value = true;
      final response = await _dio.get(ApiConstants.getEventDetail(eventId));
      if (response.statusCode == 200) {
        List<dynamic> rawData = response.data['results'] ?? response.data;
        participants.value = rawData.map((item) => {
          "name": item['name'] ?? 'Không rõ',
          "location": item['location'] ?? 'Chưa cập nhật',
          "date": item['date'] ?? '',
          "avatar": item['avatar'],
          "initials": item['initials'] ?? 'NN',
        }).toList();
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tải danh sách người tham gia.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> exportList() async {
    if (eventData.isEmpty || eventData['id'] == null) {
      Get.snackbar('Lỗi', 'Không tìm thấy thông tin sự kiện');
      return;
    }
    try {
      isLoading.value = true;
      int eventId = eventData['id'];
      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      String savePath = "${dir!.path}/Danh_sach_nong_dan_su_kien_$eventId.xlsx";

      final response = await _dio.get(ApiConstants.exportList(eventId),
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: false,
        ),
      );
      File file = File(savePath);
      await file.writeAsBytes(response.data);

      Get.snackbar(
          'Thành công',
          'Đã xuất danh sách Excel!',
          backgroundColor: Colors.green[600],
          colorText: Colors.white
      );

      await OpenFilex.open(savePath);

    } catch (e) {
      print("Lỗi export Excel: $e");
      Get.snackbar('Thất bại', 'Không thể xuất danh sách Excel');
    } finally {
      isLoading.value = false;
    }
  }

}