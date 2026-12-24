import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/utils/dialog_helper.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._repository);

  final AuthRepository _repository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();

  final Rx<TheStates> state = TheStates.initial.obs;

  /// Validates the form, then requests the reset email.
  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await sendResetLink(email: emailController.text.trim());
  }

  Future<void> sendResetLink({required String email}) async {
    state.value = TheStates.loading;
    final result = await _repository.forgotPassword(email: email);
    result.fold(
      (error) {
        state.value = TheStates.error;
        DialogHelper.showSnackBar(error.message);
      },
      (_) {
        state.value = TheStates.success;
        Get.back<void>();
        DialogHelper.showSnackBar('Check your email for a reset link');
      },
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
