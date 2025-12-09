// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:vibebuy/features/authentication/domain/usecase/get_current_user_usecase.dart' hide SignUpParams, SignInParams, SignInWithFacebookUseCase, SendOtpUseCase;
import 'package:vibebuy/features/authentication/domain/usecase/sign_in_usecase.dart' hide SignInWithGoogleUseCase;
import 'package:vibebuy/features/authentication/domain/usecase/sign_up_usecase.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_event.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailAndPasswordUseCase signInWithEmailAndPasswordUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final SignInWithFacebookUseCase signInWithFacebookUseCase;
  final SignUpWithEmailAndPasswordUseCase signUpWithEmailAndPasswordUseCase;
  final SignUpWithGoogleUseCase signUpWithGoogleUseCase;
  final SignUpWithFacebookUseCase signUpWithFacebookUseCase;
  final SendOtpUseCase sendOtpUseCase;
  final SignInWithPhoneNumberUseCase signInWithPhoneNumberUseCase;
  final SignUpWithPhoneNumberUseCase signUpWithPhoneNumberUseCase;
  final SignOutUseCase signOutUseCase;
  final AuthRepository authRepository;
  AuthBloc({
    required this.signInWithEmailAndPasswordUseCase,
    required this.signInWithGoogleUseCase,
    required this.signInWithFacebookUseCase,
    required this.signUpWithEmailAndPasswordUseCase,
    required this.signUpWithGoogleUseCase,
    required this.signUpWithFacebookUseCase,
    required this.sendOtpUseCase,
    required this.signInWithPhoneNumberUseCase,
    required this.signUpWithPhoneNumberUseCase,
    required this.signOutUseCase,
    required this.authRepository, required Object getCurrentUserUseCase, required Object verifyOtpUseCase, required Object signInUseCase,
  }) : super(const AuthInitial()) {
    on<SignInRequested>(_onSignInRequested);
    on<SignInWithGoogleRequested>(_onSignInWithGoogleRequested);
    on<SignInWithFacebookRequested>(_onSignInWithFacebookRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignUpWithGoogleRequested>(_onSignUpWithGoogleRequested);
    on<SignUpWithFacebookRequested>(_onSignUpWithFacebookRequested);
    on<SendOtpRequested>(_onSendOtpRequested);
    on<SignInWithPhoneNumberRequested>(_onSignInWithPhoneNumberRequested);
    on<SignUpWithPhoneNumberRequested>(_onSignUpWithPhoneNumberRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<AuthStatusChecked>(_onAuthStatusChecked);
    on<ResetAuthState>((event, emit) => emit(const AuthInitial()));
    on<SkipLoginRequested>(_onSkipLoginRequested);


    authRepository.authStateChanges.listen((user) {
      if (user != null) {
        if (state is! AuthAuthenticated || (state is AuthAuthenticated && state != user)) {
          emit(AuthAuthenticated(user: user));
        }
      } else {
        if (state is! AuthUnauthenticated) {
          emit(const AuthUnauthenticated());
        }
      }
    });
  }

  Future<void> _onSignInRequested(SignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signInWithEmailAndPasswordUseCase(
      SignInParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignInWithGoogleRequested(SignInWithGoogleRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signInWithGoogleUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignInWithFacebookRequested(SignInWithFacebookRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signInWithFacebookUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignUpRequested(SignUpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signUpWithEmailAndPasswordUseCase(
      SignUpParams(username: event.username, email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignUpWithGoogleRequested(SignUpWithGoogleRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signUpWithGoogleUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignUpWithFacebookRequested(SignUpWithFacebookRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signUpWithFacebookUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSendOtpRequested(SendOtpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await sendOtpUseCase(SendOtpParams(phoneNumber: event.phoneNumber));
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (verificationId) => emit(AuthOtpSent(verificationId: verificationId, phoneNumber: event.phoneNumber)),
    );
  }

  Future<void> _onSignInWithPhoneNumberRequested(SignInWithPhoneNumberRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signInWithPhoneNumberUseCase(
      SignInPhoneParams(verificationId: event.verificationId, smsCode: event.smsCode),
    );
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignUpWithPhoneNumberRequested(SignUpWithPhoneNumberRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signUpWithPhoneNumberUseCase(
      SignUpPhoneParams(
        verificationId: event.verificationId,
        smsCode: event.smsCode,
        username: event.username,
      ),
    );
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSignOutRequested(SignOutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signOutUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure: failure)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }

  Future<void> _onAuthStatusChecked(AuthStatusChecked event, Emitter<AuthState> emit) async {
    final result = await authRepository.getCurrentUser();
    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  Future<void> _onSkipLoginRequested(
    SkipLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthGuest());
  }
}