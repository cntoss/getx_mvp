import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/utils/app_validators.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/common_button.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/custom_text_field.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/note_form_controller.dart';

class NoteFormScreen extends StatelessWidget {
  const NoteFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NoteFormController>();
    return Scaffold(
      appBar: AppBar(title: Text(controller.isEditing ? 'Edit' : 'New')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: controller.titleController,
                  label: 'Title',
                  validator: (value) =>
                      AppValidators.required(value, field: 'Title'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.descriptionController,
                  label: 'Description',
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 24),
                Obx(
                  () => CommonButton(
                    label: 'Save',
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
