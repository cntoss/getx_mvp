import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/core/preferences/preferences.dart';
import 'package:getx_mvp_template/features/auth/data/repository/fake_auth_repository.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/login_controller.dart';
import 'package:getx_mvp_template/features/common/presentation/controller/global_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GlobalController global;
  late LoginController controller;

  setUp(() {
    Get.testMode = true;
    FlutterSecureStorage.setMockInitialValues({});
    global = GlobalController(Preferences(const FlutterSecureStorage()));
    controller = LoginController(
      FakeAuthRepository(delay: Duration.zero),
      global,
    );
  });

  tearDown(Get.reset);

  test('a successful login starts a session that survives a restart', () async {
    await controller.login(email: 'dev@example.com', password: 'secret1');

    expect(controller.state.value, TheStates.success);
    expect(global.user.value?.email, 'dev@example.com');

    final restarted = GlobalController(
      Preferences(const FlutterSecureStorage()),
    );
    expect(await restarted.restoreSession(), isTrue);
    expect(restarted.user.value?.email, 'dev@example.com');
  });

  test('a rejected login leaves the user signed out', () async {
    await controller.login(email: 'dev@example.com', password: 'wrongpass');

    expect(controller.state.value, TheStates.error);
    expect(global.isLoggedIn, isFalse);
  });
}
