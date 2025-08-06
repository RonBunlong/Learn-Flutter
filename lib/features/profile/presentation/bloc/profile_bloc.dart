import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/profile/domain/usecases/update_user_profile_usecase.dart';
import 'package:vibebuy/features/profile/domain/usecases/upload_profile_picture_usecase.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_event.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UpdateUserProfileUseCase _updateUserProfileUseCase;
  final UploadProfilePictureUseCase _uploadProfilePictureUseCase;

  ProfileBloc({
    required UpdateUserProfileUseCase updateUserProfileUseCase,
    required UploadProfilePictureUseCase uploadProfilePictureUseCase,
  })  : _updateUserProfileUseCase = updateUserProfileUseCase,
        _uploadProfilePictureUseCase = uploadProfilePictureUseCase,
        super(ProfileInitial()) {
    on<UpdateUserProfile>(_onUpdateUserProfile);
  }

  Future<void> _onUpdateUserProfile(UpdateUserProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    String? photoUrl;

    if (event.imageFile != null) {
      final uploadResult = await _uploadProfilePictureUseCase(
        UploadProfilePictureParams(userId: event.userId, imageFile: event.imageFile!),
      );
      uploadResult.fold(
        (failure) {
          emit(ProfileError(message: failure.message));
          return;
        },
        (url) => photoUrl = url,
      );
    }

    final updateResult = await _updateUserProfileUseCase(
      UpdateUserProfileParams(userId: event.userId, name: event.name, email: event.email, photoUrl: photoUrl),
    );

    updateResult.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (_) => emit(ProfileUpdateSuccess()),
    );
  }
}