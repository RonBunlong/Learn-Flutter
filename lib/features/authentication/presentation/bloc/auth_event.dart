// part of 'auth_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// The base class for all authentication-related events.
@immutable
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// Event to request sign-in with email and password.
class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

/// Event to request sign-in with Google.
class SignInWithGoogleRequested extends AuthEvent {
  const SignInWithGoogleRequested();
}

/// Event to request sign-in with Facebook.
class SignInWithFacebookRequested extends AuthEvent {
  const SignInWithFacebookRequested();
}

/// Event to request sign-up with email and password.
class SignUpRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;

  const SignUpRequested({required this.username, required this.email, required this.password});

  @override
  List<Object> get props => [username, email, password];
}

/// Event to request sign-up with Google.
class SignUpWithGoogleRequested extends AuthEvent {
  const SignUpWithGoogleRequested();
}

/// Event to request sign-up with Facebook.
class SignUpWithFacebookRequested extends AuthEvent {
  const SignUpWithFacebookRequested();
}

/// Event to request sending an OTP to a phone number.
class SendOtpRequested extends AuthEvent {
  final String phoneNumber;

  const SendOtpRequested({required this.phoneNumber});

  @override
  List<Object> get props => [phoneNumber];
}

class VerifyOtpRequested extends AuthEvent {
  final String verificationId;
  final String smsCode;
  const VerifyOtpRequested({required this.verificationId, required this.smsCode});
  @override
  List<Object> get props => [verificationId, smsCode];
}

/// Event to request sign-in with a phone number and SMS code.
class SignInWithPhoneNumberRequested extends AuthEvent {
  final String verificationId;
  final String smsCode;

  const SignInWithPhoneNumberRequested({
    required this.verificationId,
    required this.smsCode,
  });

  @override
  List<Object> get props => [verificationId, smsCode];
}

/// Event to request sign-up with a phone number, SMS code, and username.
class SignUpWithPhoneNumberRequested extends AuthEvent {
  final String verificationId;
  final String smsCode;
  final String username;

  const SignUpWithPhoneNumberRequested({
    required this.verificationId,
    required this.smsCode,
    required this.username,
  });

  @override
  List<Object> get props => [verificationId, smsCode, username];
}

/// Event to request sign-out.
class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

/// Event to check the current authentication status.
class AuthStatusChecked extends AuthEvent {
  const AuthStatusChecked();
}

/// Event to reset the authentication state (e.g., after OTP sent, go back to initial).
class ResetAuthState extends AuthEvent {
  const ResetAuthState();
}

class SkipLoginRequested extends AuthEvent {}