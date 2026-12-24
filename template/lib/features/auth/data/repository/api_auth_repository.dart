import 'package:dartz/dartz.dart';
import 'package:getx_mvp_template/core/network/errors/app_error.dart';
import 'package:getx_mvp_template/core/utils/logger.dart';
import 'package:getx_mvp_template/features/auth/data/model/auth_session_model.dart';
import 'package:getx_mvp_template/features/auth/data/repository/auth_repository.dart';
import 'package:getx_mvp_template/features/auth/data/source/auth_remote_source.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._source);

  final AuthRemoteSource _source;

  @override
  Future<Either<AppError, AuthSessionModel>> login({
    required String email,
    required String password,
  }) {
    return _guard(() => _source.login(email: email, password: password));
  }

  @override
  Future<Either<AppError, AuthSessionModel>> signup({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(
      () => _source.signup(name: name, email: email, password: password),
    );
  }

  @override
  Future<Either<AppError, Unit>> forgotPassword({required String email}) {
    return _guard(() async {
      await _source.forgotPassword(email: email);
      return unit;
    });
  }

  Future<Either<AppError, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Object catch (error, stackTrace) {
      Logger.error('Auth request failed', error, stackTrace);
      return Left(AppError.from(error));
    }
  }
}
