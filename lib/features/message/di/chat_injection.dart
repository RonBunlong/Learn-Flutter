import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/message/presentation/bloc/chat_bloc.dart';

final sl = GetIt.instance;

void initChatFeature() {
  // Register the ChatBloc as a factory, so a new instance is created each time.
  sl.registerFactory(() => ChatBloc());
}