import 'package:vibebuy/features/authentication/domain/entities/user.dart';

class UserModel extends UserEntity {
  /// Constructor for [UserModel].
  const UserModel({
    required super.id,
    required super.email,
    required super.username,
    required super.createdAt,
    super.photoUrl,
  });

  /// Factory constructor to create a [UserModel] from a JSON map.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String,
      username: map['name'] as String,
      photoUrl: map['profilePicture'] as String?, createdAt: '',
    );
  }

  /// Converts this [UserModel] instance to a JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': username,
      'profilePicture': photoUrl,
    };
  }

  /// Converts this [UserModel] instance to a [UserEntity].
  /// Since UserModel extends UserEntity, this simply returns itself.
  UserEntity toEntity() => this;
}