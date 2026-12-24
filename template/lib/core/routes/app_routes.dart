import 'package:get/get.dart';
import 'package:getx_mvp_template/features/auth/presentation/controllers/auth_bindings.dart';
import 'package:getx_mvp_template/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:getx_mvp_template/features/auth/presentation/screens/login_screen.dart';
import 'package:getx_mvp_template/features/auth/presentation/screens/signup_screen.dart';
import 'package:getx_mvp_template/features/home/presentation/controllers/home_bindings.dart';
import 'package:getx_mvp_template/features/home/presentation/screens/home_screen.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/note_form_bindings.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_bindings.dart';
import 'package:getx_mvp_template/features/notes/presentation/screens/note_detail_screen.dart';
import 'package:getx_mvp_template/features/notes/presentation/screens/note_form_screen.dart';
import 'package:getx_mvp_template/features/notes/presentation/screens/notes_screen.dart';
import 'package:getx_mvp_template/features/splash/presentation/controllers/splash_bindings.dart';
import 'package:getx_mvp_template/features/splash/presentation/screens/splash_screen.dart';

/// Route names. Navigate with `Get.toNamed(AppRoutes.x)`.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String notes = '/notes';
  static const String noteDetail = '/notes/detail';
  static const String noteForm = '/notes/form';
  // getx_mvp:route-names
}

/// Every route in the app, each with its bindings.
class AppPages {
  const AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBindings(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBindings(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
      binding: AuthBindings(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBindings(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBindings(),
    ),
    GetPage(
      name: AppRoutes.notes,
      page: () => const NotesScreen(),
      binding: NotesBindings(),
    ),
    GetPage(
      name: AppRoutes.noteDetail,
      page: () => const NoteDetailScreen(),
      binding: NotesBindings(),
    ),
    GetPage(
      name: AppRoutes.noteForm,
      page: () => const NoteFormScreen(),
      binding: NoteFormBindings(),
    ),
    // getx_mvp:route-pages
  ];
}
