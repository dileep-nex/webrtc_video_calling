import 'package:get/get.dart';
import 'package:webrtc_video_calling/app/module/video_call/controller/video_calling_controller.dart';

class VideoCallingBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<VideoCallingController>(VideoCallingController());
  }
}