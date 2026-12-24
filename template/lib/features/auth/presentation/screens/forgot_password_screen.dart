import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/utils/app_validators.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/common_button.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/custom_text_field.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/forgot_password_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Enter your email and we will send you a link to reset '
                  'your password.',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.email,
                ),
                const SizedBox(height: 24),
                Obx(
                  () => CommonButton(
                    label: 'Send reset link',
                    isLoading: controller.state.value.isLoading,
                    onPressed: controller.submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
