import 'package:getx_mvp_template/features/common/data/models/user_model.dart';

/// What the API returns after a successful login or signup.
class AuthSessionModel {
  const AuthSessionModel({
    required this.user,
    required this.accessToken,
    this.refreshToken,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
    );
  }

  final UserModel user;
  final String accessToken;
  final String? refreshToken;
}
