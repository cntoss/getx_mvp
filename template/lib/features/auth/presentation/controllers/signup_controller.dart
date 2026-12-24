import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

class SignupController extends GetxController {
  SignupController(this._repository, this._global);

  final AuthRepository _repository;
  final GlobalController _global;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  final Rx<TheStates> state = TheStates.initial.obs;

  /// Validates the form, then creates the account.
  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await signup(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
    );
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state.value = TheStates.loading;
    final result = await _repository.signup(
      name: name,
      email: email,
      password: password,
    );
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
