import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/core/app_router/app_router.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_bloc.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:vibebuy/features/settings/presentation/bloc/settings_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/themes/app_themes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<AuthBloc>()),
        
        BlocProvider.value(value: sl<CartBloc>()),

        BlocProvider.value(value: sl<CheckoutBloc>()),

        BlocProvider.value(value: sl<AddressBloc>()),
        
        BlocProvider.value(value: sl<FavoriteBloc>()),

        BlocProvider.value(value: sl<SettingsBloc>()),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          return Builder(builder: (context) {
            final appRouter = AppRouter(authBloc: context.read<AuthBloc>());
            
            return MaterialApp.router(
              title: 'VibeBuy',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: settingsState.themeMode,
              locale: settingsState.locale,
              routerConfig: appRouter.router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              onGenerateTitle: (context) {
                return AppLocalizations.of(context)!.appName;
              },
            );
          });
        },
      ),
    );
  }
}
