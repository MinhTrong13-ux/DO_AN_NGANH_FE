import 'dart:io';
import 'package:agritech_app/core/network/api_client.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_constants.dart';
import '../../../shared/controllers/location_mixin.dart';
import 'company_home_controller.dart';
import 'company_main_controller.dart';

class EventFormController extends GetxController with LocationMixin {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final maxParticipantsController = TextEditingController(text: '100');
  var selectedImage = Rxn<File>();
  var existingImageUrl = RxnString();
  var startDate = Rxn<DateTime>();
  var startTime = Rxn<TimeOfDay>();
  var endDate = Rxn<DateTime>();
  var endTime = Rxn<TimeOfDay>();
  var isUpdate = false.obs;
  int? eventId;
  final dateFormat = DateFormat('dd/MM/yyyy');
  final ImagePicker _picker = ImagePicker();
  final dio.Dio _dio = ApiClient.instance;

  @override
  dio.Dio get dioClient => _dio;
  @override
  void onInit() {
    super.onInit();
    _checkModeAndLoadData();
  }
  void _checkModeAndLoadData() {
    if (Get.arguments != null && Get.arguments['event'] != null) {
      isUpdate.value = true;
      final event = Get.arguments['event'];
      eventId = event['id'];
      titleController.text = event['title'] ?? '';
      contentController.text = event['content'] ?? '';
      existingImageUrl.value = event['image_url'];
      if (event['max_participants'] != null) {
        maxParticipantsController.text = event['max_participants'].toString();
      }
      if (event['start_date'] != null) {
        final start = DateTime.parse(event['start_date']).toLocal();
        startDate.value = start;
        startTime.value = TimeOfDay.fromDateTime(start);
      }
      if (event['end_date'] != null) {
        final end = DateTime.parse(event['end_date']).toLocal();
        endDate.value = end;
        endTime.value = TimeOfDay.fromDateTime(end);
      }
      fetchProvinces(
        initialProvinceName: event['province'],
        initialCommuneName: event['commune'],
      );
    } else {
      fetchProvinces();
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        selectedImage.value = File(image.path);
        existingImageUrl.value = null;
      }
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể chọn ảnh');
    }
  }
  Future<void> selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100),
    );
    if (picked != null) isStart ? startDate.value = picked : endDate.value = picked;
  }

  Future<void> selectTime(BuildContext context, bool isStart) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) isStart ? startTime.value = picked : endTime.value = picked;
  }

  String _combineDateTime(DateTime date, TimeOfDay time) {
    final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    return dateTime.toIso8601String();
  }

  Future<void> submitForm() async {
    if (titleController.text
        .trim()
        .isEmpty || contentController.text
        .trim()
        .isEmpty) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng nhập tên và nội dung sự kiện',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }
    if (selectedProvinceId.value == null || selectedCommuneId.value == null) {
      Get.snackbar('Thiếu thông tin', 'Vui lòng chọn Tỉnh và Xã',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }
    if (startDate.value == null || startTime.value == null ||
        endDate.value == null || endTime.value == null) {
      Get.snackbar('Thiếu thông tin',
          'Vui lòng chọn đầy đủ ngày giờ bắt đầu và kết thúc',
          backgroundColor: Colors.red[400], colorText: Colors.white);
      return;
    }

    Map<String, dynamic> requestData = {
      'title': titleController.text.trim(),
      'content': contentController.text.trim(),
      'province': selectedProvinceId.value,
      'commune': selectedCommuneId.value,
      'start_date': _combineDateTime(startDate.value!, startTime.value!),
      'end_date': _combineDateTime(endDate.value!, endTime.value!),
      'max_participants': int.tryParse(maxParticipantsController.text.trim()) ??
          100,
    };

    dio.FormData formData = dio.FormData.fromMap(requestData);

    if (selectedImage.value != null) {
      String filePath = selectedImage.value!.path;
      String fileName = filePath
          .split('/')
          .last;
      formData.files.add(MapEntry('image',
          await dio.MultipartFile.fromFile(filePath, filename: fileName)));
    }

    try {
      if (isUpdate.value) {
        final response = await _dio.put(
            ApiConstants.updateEvent(eventId!), data: formData);
        if (response.statusCode == 200 || response.statusCode == 204) {
          Get.back(result: true);
          Get.snackbar('Thành công', 'Cập nhật sự kiện thành công!',
              backgroundColor: Colors.green[600], colorText: Colors.white);
        }
      } else {
        final response = await _dio.post(ApiConstants.events, data: formData);
        if (response.statusCode == 200 || response.statusCode == 201) {
          Get.snackbar('Thành công', 'Đăng sự kiện thành công!',
              backgroundColor: Colors.green[600], colorText: Colors.white);
          _resetForm();
          if (Get.isRegistered<CompanyHomeController>()) {
            Get.find<CompanyHomeController>().fetchMyEvents(isRefresh: true);
          }
        Get.find<CompanyMainController>().changeBottomNavIndex(0);
        }
      }
    } on dio.DioException catch (e) {
      print("Lỗi API Event: ${e.response?.data}");
      Get.snackbar(
        'Thất bại',
        'Không thể lưu sự kiện. Vui lòng thử lại!',
        backgroundColor: Colors.red[600],
        colorText: Colors.white,
      );
    } catch (e) {
      print("Lỗi không xác định: $e");
    }
  }
  void _resetForm() {
    titleController.clear();
    contentController.clear();
    maxParticipantsController.text = '100';
    selectedImage.value = null;
    existingImageUrl.value = null;
    startDate.value = null;
    startTime.value = null;
    endDate.value = null;
    endTime.value = null;
    selectedProvinceId.value = null;
    selectedCommuneId.value = null;
    isUpdate.value = false;
    eventId = null;
  }
}