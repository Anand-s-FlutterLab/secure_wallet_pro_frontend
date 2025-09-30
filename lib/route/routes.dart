import 'package:go_router/go_router.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/forgot_password.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/login.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/verification.dart';
import 'package:secure_wallet_pro_frontend/feature/home/presentation/dashboard.dart';
import 'package:secure_wallet_pro_frontend/route/route_names.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: RouteNames.login,
      name: RouteNames.login,
      builder: (context, state) {
        return const LoginScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.verification,
          name: RouteNames.verification,
          builder: (context, state) {
            return const VerificationScreen();
          },
        ),
        GoRoute(
          path: RouteNames.forgotPassword,
          name: RouteNames.forgotPassword,
          builder: (context, state) {
            return const ForgotPassword();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.dashboard,
      name: RouteNames.dashboard,
      builder: (context, state) {
        return const DashboardScreen();
      },
    ),
  ],
);
