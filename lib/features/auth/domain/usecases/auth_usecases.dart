import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class SignInWithGoogleUseCase {
  final AuthRepository repository;

  SignInWithGoogleUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return repository.signInWithGoogle();
  }
}

class SignOutUseCase {
  final AuthRepository repository;

  SignOutUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return repository.signOut();
  }
}

class IsUserLoggedInUseCase {
  final AuthRepository repository;

  IsUserLoggedInUseCase(this.repository);

  Future<Either<Failure, bool>> call() async {
    return repository.isUserLoggedIn();
  }
}

class GetCurrentUserIdUseCase {
  final AuthRepository repository;

  GetCurrentUserIdUseCase(this.repository);

  Future<Either<Failure, String?>> call() async {
    return repository.getCurrentUserId();
  }
}
