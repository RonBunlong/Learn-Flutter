import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_event.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/authentication/presentation/widgets/auth_form_field.dart';
import 'package:vibebuy/l10n/app_localizations.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      print(
          "Flutter Sending: ${_emailController.text} / ${_passwordController.text}");
      context.read<AuthBloc>().add(
            SignInRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.toString())),
              );
          }
          if (state is AuthAuthenticated) {
            context.go(AppRoutes.home);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.welcomeMessage,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    AppDimensions.verticalSpaceLarge,
                    AuthFormField(
                      controller: _emailController,
                      labelText: l10n.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email Cannot Be Empty';
                        }
                        return null;
                      },
                    ),
                    AppDimensions.verticalSpaceMedium,
                    AuthFormField(
                      controller: _passwordController,
                      labelText: l10n.password,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password Cannot Be Empty';
                        }
                        return null;
                      },
                    ),
                    AppDimensions.verticalSpaceSmall,
                    Row(
                      children: [
                        Spacer(),
                        TextButton(
                          onPressed: () => context.push(AppRoutes.signup),
                          child:
                              Text('${l10n.dontHaveAnAccount} ${l10n.signup}'),
                        ),
                      ],
                    ),
                    AppDimensions.verticalSpaceSmall,
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(l10n.login),
                    ),
                    AppDimensions.verticalSpaceLarge,
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text('OR'),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    AppDimensions.verticalSpaceLarge,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // Dispatch Facebook login event
                            context
                                .read<AuthBloc>()
                                .add(SignInWithFacebookRequested());
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage: const AssetImage(
                                'assets/icons/facebook_icon_logo.png'),
                          ),
                        ),
                        AppDimensions.horizontalSpaceXLarge,
                        GestureDetector(
                          onTap: () {
                            // Dispatch Google login event
                            context
                                .read<AuthBloc>()
                                .add(SignInWithGoogleRequested());
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage: const AssetImage(
                                'assets/icons/google_icon_logo.png'),
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                        AppDimensions.horizontalSpaceXLarge,
                        GestureDetector(
                          onTap: () {
                            // Dispatch Phone login event (you might want to navigate to a phone auth page)
                            // context.read<AuthBloc>().add(SignInWithPhoneRequested());
                            // Or navigate: context.push(AppRoutes.phoneLogin);
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage: const AssetImage(
                                'assets/icons/phone_icon_logo.png'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    TextButton(
                      child: const Text('Continue as Guest'),
                      onPressed: () {
                        // Add the new event
                        context.read<AuthBloc>().add(SkipLoginRequested());
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
