import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/auth_usecases.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatusEvent extends AuthEvent {
  const AuthCheckStatusEvent();
}

class SignInWithGoogleEvent extends AuthEvent {
  const SignInWithGoogleEvent();
}

class SignOutEvent extends AuthEvent {
  const SignOutEvent();
}

// States
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final String userId;

  const AuthAuthenticated(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final SignOutUseCase signOutUseCase;
  final IsUserLoggedInUseCase isUserLoggedInUseCase;
  final GetCurrentUserIdUseCase getCurrentUserIdUseCase;

  AuthBloc({
    required this.signInWithGoogleUseCase,
    required this.signOutUseCase,
    required this.isUserLoggedInUseCase,
    required this.getCurrentUserIdUseCase,
  }) : super(const AuthInitial()) {
    on<AuthCheckStatusEvent>(_onAuthCheckStatus);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignOutEvent>(_onSignOut);
  }

  Future<void> _onAuthCheckStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await isUserLoggedInUseCase.call();

    final isLoggedIn = result.fold<bool?>(
      (failure) {
        emit(AuthError(failure.message));
        return null;
      },
      (value) => value,
    );

    if (isLoggedIn == null) {
      return;
    }

    if (!isLoggedIn) {
      emit(const AuthUnauthenticated());
      return;
    }

    final userResult = await getCurrentUserIdUseCase.call();
    userResult.fold(
      (failure) => emit(AuthError(failure.message)),
      (userId) {
        if (userId == null || userId.isEmpty) {
          emit(const AuthUnauthenticated());
        } else {
          emit(AuthAuthenticated(userId));
        }
      },
    );
  }

  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    debugPrint('AuthBloc: Starting Google Sign-In...');
    emit(const AuthLoading());

    final result = await signInWithGoogleUseCase.call();

    final isSuccess = result.fold<bool>(
      (failure) {
        debugPrint('AuthBloc: Sign-In Failure: ${failure.message}');
        emit(AuthError(failure.message));
        return false;
      },
      (_) {
        debugPrint('AuthBloc: Sign-In Success');
        return true;
      },
    );

    if (!isSuccess) {
      return;
    }

    final userResult = await getCurrentUserIdUseCase.call();
    userResult.fold(
      (failure) {
        debugPrint('AuthBloc: Get User ID Failure: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (userId) {
        debugPrint('AuthBloc: Current User ID: $userId');
        if (userId == null || userId.isEmpty) {
          emit(const AuthUnauthenticated());
        } else {
          emit(AuthAuthenticated(userId));
        }
      },
    );
  }

  Future<void> _onSignOut(
    SignOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await signOutUseCase.call();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }
}
