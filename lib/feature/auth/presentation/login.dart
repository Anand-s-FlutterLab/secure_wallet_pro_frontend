import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secure_wallet_pro_frontend/route/route_names.dart';
import 'package:secure_wallet_pro_frontend/shared/widgets/common_svg_viewer.dart';
import 'package:secure_wallet_pro_frontend/shared/widgets/common_text_form_field.dart';
import '../../../core/constants/images.dart';
import '../../../shared/widgets/custom_buttons.dart';
import 'forgot_password.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void initState() {
    if (kDebugMode) {
      _emailController.text = "anand@securewallet.com";
      _passwordController.text = "Anand@1345";
    }
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    // if (kDebugMode) {
    //   try {
    //     await FirebaseAuth.instance.signInWithEmailAndPassword(
    //       email: _emailController.text,
    //       password: _passwordController.text,
    //     );
        
    //     final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    //     log('Debug login successful, token: ${token?.substring(0, 20)}...');
        
    //     context.goNamed(RouteNames.dashboard);
    //   } catch (e) {
    //     _showErrorSnackBar('Debug login failed: $e');
    //   }
    //   return;
    // }
    if (_loginFormKey.currentState!.validate()) {
      await ref
          .read(loginNotifierProvider.notifier)
          .login(_emailController.text, _passwordController.text);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loginState = ref.watch(loginNotifierProvider);

    ref.listen(loginNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (response) {
          if (response != null) {
            if (response.success) {
              _showSuccessSnackBar(response.data!.message);
              context.goNamed(RouteNames.verification);
            } else {
              _showErrorSnackBar(response.message);
            }
          }
        },
        error: (error, stackTrace) {
          _showErrorSnackBar('An unexpected error occurred. Please try again.');
        },
      );
    });

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _loginFormKey,
            child: SingleChildScrollView(
              child: Column(
                spacing: 20,
                children: [
                  CommonSvgViewer(
                    assetPath: AppIcons.appIcon,
                    height: 100,
                    width: 100,
                  ),
                  Text("Welcome Back!", style: theme.textTheme.displayMedium),
                  Text(
                    "Login to your account",
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 10),
                  CommonTextFormField(
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    hintText: "name@example.com",
                    labelText: "Email address",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  CommonTextFormField(
                    labelText: "Password",
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPassword(),
                          ),
                        );
                      },
                      child: Text("Forgot password?"),
                    ),
                  ),
                  CommonAppButton(
                    type: CommonButtonType.primary,
                    text: 'Login',
                    onPressed: _handleLogin,
                    isLoading: loginState.isLoading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
