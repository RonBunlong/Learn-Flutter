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

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            SignUpRequested(
              username: _usernameController.text.trim(),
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
      // appBar: AppBar(title: Text(l10n.signup)),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.failure.message),
                ),
              );
          }
          if (state is AuthAuthenticated) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(l10n.signupSuccessful)),
              );
            // Navigate to home or another page after successful signup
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
                    Text(l10n.signup,
                        style: Theme.of(context).textTheme.headlineMedium),
                    AppDimensions.verticalSpaceLarge,
                    AuthFormField(
                      controller: _usernameController,
                      labelText: l10n.username,
                    ),
                    AppDimensions.verticalSpaceLarge,
                    AuthFormField(
                      controller: _emailController,
                      labelText: l10n.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    AppDimensions.verticalSpaceMedium,
                    AuthFormField(
                      controller: _passwordController,
                      labelText: l10n.password,
                      isPassword: true,
                    ),
                    AppDimensions.verticalSpaceMedium,
                    AuthFormField(
                      controller: _confirmPasswordController,
                      labelText: l10n.confirmPassword,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'This field cannot be empty';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    AppDimensions.verticalSpaceSmall,
                    Row(
                      children: [
                        Spacer(),
                        TextButton(
                          onPressed: () => context.pop(),
                          child: Text(l10n.alreadyHaveAnAccount + l10n.login),
                        ),
                      ],
                    ),
                    AppDimensions.verticalSpaceSmall,
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(l10n.signup),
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
                            context
                                .read<AuthBloc>()
                                .add(SignUpWithFacebookRequested());
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage: AssetImage(
                                'assets/icons/facebook_icon_logo.png'),
                          ),
                        ),
                        AppDimensions.horizontalSpaceXLarge,
                        GestureDetector(
                          onTap: () {
                            context
                                .read<AuthBloc>()
                                .add(SignUpWithGoogleRequested());
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage:
                                AssetImage('assets/icons/google_icon_logo.png'),
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                        AppDimensions.horizontalSpaceXLarge,
                        GestureDetector(
                          onTap: () {
                            context.read<AuthBloc>().add(
                                SignUpWithPhoneNumberRequested(
                                    verificationId: '',
                                    smsCode: '',
                                    username: ''));
                          },
                          child: CircleAvatar(
                            radius: AppDimensions.iconSizeLarge,
                            backgroundImage:
                                AssetImage('assets/icons/phone_icon_logo.png'),
                          ),
                        ),
                      ],
                    ),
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
