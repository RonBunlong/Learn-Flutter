import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String username;
  final String createdAt;
  final String? photoUrl; // Made nullable for flexibility

  const UserEntity({
    required this.id,
    required this.email,
    required this.username,
    required this.createdAt,
    this.photoUrl,
  });

  /// Represents an unauthenticated user.
  static const empty = UserEntity(id: '', email: '', username: '', createdAt: '');

  @override
  List<Object?> get props => [id, email, username, photoUrl];
}
