import 'package:data_command_center/controller/forms_controller.dart';
import 'package:get/get.dart';


class ControllerBinding extends Bindings {
  @override
  void dependencies() {

    Get.put<FormsController>(FormsController());

  }
}
