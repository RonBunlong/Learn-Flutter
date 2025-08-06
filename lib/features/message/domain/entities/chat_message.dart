import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String text;
  final String sender; // 'user' or 'bot'

  const ChatMessage({required this.text, required this.sender});

  @override
  List<Object?> get props => [text, sender];
}