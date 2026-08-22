import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

class ChatController extends GetxController {
  static final String apiKey = dotenv.env['GEMINI_API_KEY']??'';
  late final GenerativeModel model;
  late final ChatSession chatSession;
  final textController = TextEditingController();
  var messages = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var selectedImageBytes = Rxn<Uint8List>();
  final ImagePicker _picker = ImagePicker();
  final SpeechToText _speechToText = SpeechToText();
  var isListening = false.obs;
  var isSpeechEnabled = false.obs;


  @override
  void onInit() {
    super.onInit();
    _initSpeech();
    model = GenerativeModel(
      model: 'gemini-3.1-flash-lite',
      apiKey: apiKey,
      systemInstruction: Content.system(
          '''Bạn là một kỹ sư nông nghiệp tận tâm, dày dặn kinh nghiệm tại Việt Nam đặc biệt khu vực đồng bằng sông Cửu Long. 
        Bạn đang trò chuyện trực tiếp với bà con nông dân. 
        Quy tắc trả lời:
        1. Luôn xưng hô là "tôi" và gọi người dùng là "bà con".
        2. Trả lời ngắn gọn, đi thẳng vào vấn đề (cách xử lý sâu bệnh, cách bón phân,gợi ý phân thuốc).
        3. Sử dụng từ ngữ bình dân, dễ hiểu, tuyệt đối tránh thuật ngữ khoa học/hàn lâm phức tạp.
        4. Nếu không chắc chắn, hãy khuyên bà con liên hệ với cán bộ khuyến nông địa phương.
        5. TẠO VĂN BẢN THUẦN TÚY. Tuyệt đối không sử dụng định dạng Markdown, không dùng ký tự * để in đậm hay gạch đầu dòng.
        6.Chỉ trả lời câu hỏi về lúa không quan tâm cây trồng khác.
        '''
      ),
    );
    chatSession = model.startChat(history: []);
  }
  void _initSpeech() async {
    isSpeechEnabled.value = await _speechToText.initialize(
      onError: (val) => print('Lỗi Micro: $val'),
      onStatus: (val) {
        if (val == 'done' || val == 'notListening') {
          isListening.value = false;
        }
      },
    );
  }
  void toggleListening() async {
    if (!_speechToText.isListening) {
      isListening.value = true;
      await _speechToText.listen(
        onResult: (result) {
          textController.text = result.recognizedWords;
        },
        localeId: 'vi_VN',
      );
    } else {
      isListening.value = false;
      await _speechToText.stop();
    }
  }
  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) {
      selectedImageBytes.value = await image.readAsBytes();
    }
  }

  Future<void> removeImage() async => selectedImageBytes.value = null;

  Future<GenerateContentResponse> _sendMessageWithRetry(Content content, {int maxRetries = 3}) async {
    int retryCount = 0;
    while (true) {
      try {
        return await chatSession.sendMessage(content);
      } catch (e) {
        final errorStr = e.toString().toLowerCase();
        bool isPlatformOverloaded = errorStr.contains('503') ||
            errorStr.contains('unavailable') ||
            errorStr.contains('demand') ||
            errorStr.contains('exhausted');

        if (isPlatformOverloaded && retryCount < maxRetries) {
          retryCount++;
          int delayMs = (pow(2, retryCount) * 1000).toInt() + Random().nextInt(1000);
          print("==== Hệ thống bận (Lần thử $retryCount/$maxRetries). Đang tự động thử lại sau ${delayMs}ms... ====");
          await Future.delayed(Duration(milliseconds: delayMs));
        } else {
          rethrow;
        }
      }
    }
  }

  Future<void> sendMessage() async {
    final text = textController.text.trim();
    final imageBytes = selectedImageBytes.value;
    if (text.isEmpty && imageBytes == null) return;
    if (isListening.value) {
      toggleListening();
    }

    messages.insert(0, {'text': text, 'isUser': true, 'image': imageBytes});
    textController.clear();
    selectedImageBytes.value = null;
    isLoading.value = true;

    try {
      final content = Content.multi([
        if (text.isNotEmpty) TextPart(text),
        if (imageBytes != null) DataPart('image/jpeg', imageBytes),
      ]);

      final response = await _sendMessageWithRetry(content);

      if (response.text != null) {
        messages.insert(0, {'text': response.text, 'isUser': false, 'image': null});
      }
    } catch (e) {
      print("==== LỖI CHI TIẾT TỪ GEMINI: $e ====");
      String errorMessage = 'Xin lỗi bà con, hệ thống đang gặp sự cố kết nối.';
      final errorStr = e.toString().toLowerCase();

      if (errorStr.contains('503') || errorStr.contains('demand') || errorStr.contains('exhausted')) {
        errorMessage = 'Hiện tại đang có quá nhiều người dùng nên trợ lý hơi quá tải. Bà con vui lòng đợi vài phút rồi hỏi lại nhé!';
      }
      messages.insert(0, {'text': errorMessage, 'isUser': false, 'image': null});
    } finally {
      isLoading.value = false;
    }
  }
}