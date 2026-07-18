import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final ApiClient apiClient;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.apiClient,
  });

  @override
  Future<Either<Failure, void>> signInWithGoogle() async {
    try {
      final AuthSessionModel session = await remoteDataSource.signInWithGoogle();
      await localDataSource.saveCurrentUserId(session.userId);
      await localDataSource.saveIdToken(session.idToken);
      apiClient.setBearerToken(session.idToken);
      return const Right(null);
    } on Exception catch (e) {
      return Left(AuthenticationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      await localDataSource.clearSession();
      apiClient.setBearerToken(null);
      return const Right(null);
    } on Exception catch (e) {
      return Left(AuthenticationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isUserLoggedIn() async {
    try {
      final userId = localDataSource.getCurrentUserId();
      final idToken = localDataSource.getCurrentIdToken();
      return Right(userId != null && userId.isNotEmpty && idToken != null && idToken.isNotEmpty);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getCurrentUserId() async {
    try {
      return Right(localDataSource.getCurrentUserId());
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
