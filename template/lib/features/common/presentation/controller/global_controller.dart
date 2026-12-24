import 'dart:convert';

import 'package:get/get.dart';
import 'package:getx_mvp_template/core/preferences/preferences.dart';
import 'package:getx_mvp_template/core/routes/app_routes.dart';
import 'package:getx_mvp_template/features/common/data/models/user_model.dart';

/// App-wide session state: who is signed in.
class GlobalController extends GetxController {
  GlobalController(this._preferences);

  final Preferences _preferences;

  final Rxn<UserModel> user = Rxn<UserModel>();

  bool get isLoggedIn => user.value != null;

  /// Restores the stored session. Returns false when there is none.
  Future<bool> restoreSession() async {
    final token = await _preferences.getAccessToken();
    final raw = await _preferences.getUserModel();
    if (token == null || token.isEmpty || raw == null) return false;
    try {
      user.value = UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return true;
    } on Object {
      await _preferences.clearSessionData();
      return false;
    }
  }

  Future<void> startSession({
    required UserModel user,
    required String accessToken,
    String? refreshToken,
  }) async {
    await _preferences.saveAccessToken(accessToken);
    if (refreshToken != null) await _preferences.saveRefreshToken(refreshToken);
    await _preferences.saveUserModel(jsonEncode(user.toJson()));
    this.user.value = user;
  }

  Future<void> logout() async {
    await _preferences.clearSessionData();
    user.value = null;
    await Get.offAllNamed<void>(AppRoutes.login);
  }
}
