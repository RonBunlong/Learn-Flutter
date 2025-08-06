import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object> get props => [];
}

class StartConversation extends ChatEvent {}

class SendMessage extends ChatEvent {
  final String message;
  const SendMessage({required this.message});
  @override
  List<Object> get props => [message];
}