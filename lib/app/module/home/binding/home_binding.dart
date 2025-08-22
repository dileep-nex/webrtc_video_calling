
import 'package:get/get.dart';
import 'package:webrtc_video_calling/app/module/home/controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeController>(HomeController());
  }
}