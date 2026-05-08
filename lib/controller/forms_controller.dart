import 'package:data_command_center/models/formsResponseModel.dart';
import 'package:get/get.dart';

class FormsController extends GetxController {
  Rx<FormsResponseModel> allForms = FormsResponseModel.fromJson({}).obs;

  set setAllForms(FormsResponseModel data){
    allForms.value = data;
    update();
  }

}