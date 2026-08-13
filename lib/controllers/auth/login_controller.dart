import 'package:get/get.dart';

class LoginController extends GetxController {
  final obscurePassword = true.obs;

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }
}
