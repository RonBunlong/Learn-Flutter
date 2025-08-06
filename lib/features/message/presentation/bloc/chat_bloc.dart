import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/features/message/domain/entities/chat_message.dart';
import 'package:vibebuy/features/message/presentation/bloc/chat_event.dart';
import 'package:vibebuy/features/message/presentation/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc() : super(const ChatState()) {
    on<StartConversation>(_onStartConversation);
    on<SendMessage>(_onSendMessage);
  }

  void _onStartConversation(StartConversation event, Emitter<ChatState> emit) {
    emit(state.copyWith(messages: [
      const ChatMessage(
        sender: 'bot',
        text: 'Hello! How can I help you today? You can ask about "order status" or "shipping".',
      ),
    ]));
  }

  Future<void> _onSendMessage(SendMessage event, Emitter<ChatState> emit) async {
    // Add the user's message to the state
    final userMessage = ChatMessage(sender: 'user', text: event.message);
    final updatedMessages = List<ChatMessage>.from(state.messages)..add(userMessage);
    emit(state.copyWith(messages: updatedMessages));

    // Simulate bot thinking time
    await Future.delayed(const Duration(seconds: 1));

    // Generate and add the bot's response
    final botResponse = _getBotResponse(event.message);
    final finalMessages = List<ChatMessage>.from(state.messages)..add(botResponse);
    emit(state.copyWith(messages: finalMessages));
  }

  ChatMessage _getBotResponse(String userMessage) {
    final message = userMessage.toLowerCase();
    String responseText;

    if (message.contains('order status')) {
      responseText = 'To check your order status, please go to Profile > My Orders.';
    } else if (message.contains('shipping')) {
      responseText = 'We offer standard shipping for a flat rate of \$5.00. Most orders arrive within 3-5 business days.';
    } else if (message.contains('hello') || message.contains('hi')) {
      responseText = 'Hello there! How can I assist you?';
    } else {
      responseText = "Sorry, I don't understand that. Please ask about 'order status' or 'shipping'.";
    }

    return ChatMessage(sender: 'bot', text: responseText);
  }
}