import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/utils/app_validators.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/common_button.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/custom_text_field.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/signup_controller.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SignupController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: controller.nameController,
                  label: 'Name',
                  validator: (value) =>
                      AppValidators.required(value, field: 'Name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.email,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.passwordController,
                  label: 'Password',
                  obscureText: true,
                  validator: AppValidators.password,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.confirmController,
                  label: 'Confirm password',
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) => AppValidators.confirmPassword(
                    value,
                    controller.passwordController.text,
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => CommonButton(
                    label: 'Sign up',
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
