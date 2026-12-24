import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

class LoginController extends GetxController {
  LoginController(this._repository, this._global);

  final AuthRepository _repository;
  final GlobalController _global;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final Rx<TheStates> state = TheStates.initial.obs;
  final RxBool obscurePassword = true.obs;

  void toggleObscure() => obscurePassword.toggle();

  /// Validates the form, then signs in.
  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
  }

  Future<void> login({required String email, required String password}) async {
    state.value = TheStates.loading;
    final result = await _repository.login(email: email, password: password);
    await result.fold(
      (error) async {
        state.value = TheStates.error;
        DialogHelper.showSnackBar(error.message);
      },
      (session) async {
        await _global.startSession(
          user: session.user,
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );
        state.value = TheStates.success;
        await Get.offAllNamed<void>(AppRoutes.home);
      },
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
