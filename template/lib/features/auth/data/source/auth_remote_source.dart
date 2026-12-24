import 'package:getx_mvp_template/core/constants/app_endpoints.dart';
import 'package:getx_mvp_template/core/network/dio_api_client.dart';
import 'package:getx_mvp_template/features/auth/data/model/auth_session_model.dart';

/// Auth HTTP calls. Returns parsed models or throws.
class AuthRemoteSource {
  AuthRemoteSource(this._client);

  final DioApiClient _client;

  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      AppEndpoints.login,
      body: {'email': email, 'password': password},
    );
    return AuthSessionModel.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthSessionModel> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      AppEndpoints.signup,
      body: {'name': name, 'email': email, 'password': password},
    );
    return AuthSessionModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> forgotPassword({required String email}) async {
    await _client.post(AppEndpoints.forgotPassword, body: {'email': email});
  }
}
