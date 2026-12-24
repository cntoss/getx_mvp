import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/features/auth/data/model/auth_session_model.dart';

/// Contract the auth controllers depend on. [ApiAuthRepository] talks to the
/// backend; [FakeAuthRepository] works with no backend at all.
abstract class AuthRepository {
  Future<Either<AppError, AuthSessionModel>> login({
    required String email,
    required String password,
  });

  Future<Either<AppError, AuthSessionModel>> signup({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<AppError, Unit>> forgotPassword({required String email});
}
