import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_bloc.dart';

final sl = GetIt.instance;

void initSettingsFeature() {
  sl.registerLazySingleton(() => SettingsBloc());
}