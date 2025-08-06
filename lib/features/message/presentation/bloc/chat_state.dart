import 'package:equatable/equatable.dart';
import 'package:vibebuy/features/message/domain/entities/chat_message.dart';

class ChatState extends Equatable {
  final List<ChatMessage> messages;

  const ChatState({this.messages = const []});

  ChatState copyWith({List<ChatMessage>? messages}) {
    return ChatState(
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object> get props => [messages];
}