import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

class UploadProfilePictureUseCase implements UseCase<String, UploadProfilePictureParams> {
  final ProfileRepository repository;
  UploadProfilePictureUseCase(this.repository);
  @override
  Future<Either<Failure, String>> call(UploadProfilePictureParams params) async {
    return await repository.uploadProfilePicture(userId: params.userId, imageFile: params.imageFile);
  }
}

class UploadProfilePictureParams extends Equatable {
  final String userId;
  final File imageFile;
  const UploadProfilePictureParams({required this.userId, required this.imageFile});
  @override
  List<Object> get props => [userId, imageFile];
}