// part of 'profile_bloc.dart';

import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class UpdateUserProfile extends ProfileEvent {
  final String userId;
  final String name;
  final String email;
  final File? imageFile;
  const UpdateUserProfile({required this.userId, required this.name, required this.email, this.imageFile});
  @override
  List<Object?> get props => [userId, name, email, imageFile];
}