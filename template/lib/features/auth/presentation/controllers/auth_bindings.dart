import 'package:get/get.dart';
import 'package:getx_mvp_template/core/config/app_config.dart';
import 'package:getx_mvp_template/core/network/dio_api_client.dart';
import 'package:getx_mvp_template/features/auth/data/repository/api_auth_repository.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';
import 'package:getx_mvp_template/features/auth/data/repository/fake_auth_repository.dart';
import 'package:getx_mvp_template/features/auth/data/source/auth_remote_source.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/forgot_password_controller.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/login_controller.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/signup_controller.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

class AuthBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthRemoteSource>(
      () => AuthRemoteSource(Get.find<DioApiClient>()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AppConfig.useFakeData
          ? FakeAuthRepository()
          : ApiAuthRepository(Get.find<AuthRemoteSource>()),
      fenix: true,
    );
    Get.lazyPut<LoginController>(
      () => LoginController(
        Get.find<AuthRepository>(),
        Get.find<GlobalController>(),
      ),
      fenix: true,
    );
    Get.lazyPut<SignupController>(
      () => SignupController(
        Get.find<AuthRepository>(),
        Get.find<GlobalController>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(Get.find<AuthRepository>()),
      fenix: true,
    );
  }
}
