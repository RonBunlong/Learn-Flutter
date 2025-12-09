// part of 'auth_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';

/// The base class for all authentication-related states.
@immutable
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the authentication bloc.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// State indicating that an authentication operation is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// State indicating that a user is authenticated.
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object> get props => [user];
}

/// State indicating that no user is authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// State indicating an error occurred during an authentication operation.
class AuthError extends AuthState {
  final Failure failure;

  const AuthError({required this.failure});

  @override
  List<Object> get props => [failure];
}

/// State indicating that an OTP has been successfully sent to a phone number.
/// Contains the verification ID needed for the next step.
class AuthOtpSent extends AuthState {
  final String verificationId;
  final String phoneNumber; // Include phone number for display/context

  const AuthOtpSent({required this.verificationId, required this.phoneNumber});

  @override
  List<Object> get props => [verificationId, phoneNumber];
}

class AuthGuest extends AuthState {}