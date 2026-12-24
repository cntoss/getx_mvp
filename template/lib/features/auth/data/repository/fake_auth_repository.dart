import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/features/auth/data/model/auth_session_model.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';
import 'package:getx_mvp_template/features/common/data/models/user_model.dart';

/// In-memory auth for building screens before the backend exists. Any email
/// works with any password except the literal `wrongpass`.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  Future<Either<AppError, AuthSessionModel>> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (password == 'wrongpass') {
      return const Left(
        ApiErrorResponse('Invalid email or password', statusCode: 422),
      );
    }
    return Right(_session(name: email.split('@').first, email: email));
  }

  @override
  Future<Either<AppError, AuthSessionModel>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    return Right(_session(name: name, email: email));
  }

  @override
  Future<Either<AppError, Unit>> forgotPassword({required String email}) async {
    await Future<void>.delayed(delay);
    return const Right(unit);
  }

  AuthSessionModel _session({required String name, required String email}) {
    return AuthSessionModel(
      user: UserModel(id: '1', name: name, email: email),
      accessToken: 'fake-access-token',
    );
  }
}
