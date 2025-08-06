import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

class UpdateUserProfileUseCase implements UseCase<void, UpdateUserProfileParams> {
  final ProfileRepository repository;
  UpdateUserProfileUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(UpdateUserProfileParams params) async {
    return await repository.updateUserProfile(userId: params.userId, name: params.name, email: params.email, photoUrl: params.photoUrl);
  }
}

class UpdateUserProfileParams extends Equatable {
  final String userId;
  final String name;
  final String email;
  final String? photoUrl;
  const UpdateUserProfileParams({required this.userId, required this.name, required this.email, this.photoUrl});
  @override
  List<Object?> get props => [userId, name, email, photoUrl];
}