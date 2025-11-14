import 'package:go_router/go_router.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/forgot_password.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/login.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/verification.dart';
import 'package:secure_wallet_pro_frontend/feature/home/presentation/dashboard.dart';
import 'package:secure_wallet_pro_frontend/feature/mutual_fund/presentation/mutual_fund_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/mutual_fund/presentation/mutual_fund_details_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/mutual_fund/presentation/create_mutual_fund_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/ppf/presentation/ppf_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/ppf/presentation/create_ppf_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/jewelry/presentation/jewelry_valuation_screen.dart';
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
    GoRoute(
      path: RouteNames.mutualFundDashboard,
      name: RouteNames.mutualFundDashboard,
      builder: (context, state) {
        return const MutualFundDashboardScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.mutualFundDetails,
          name: RouteNames.mutualFundDetails,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return MutualFundDetailsScreen(mutualFundId: id);
          },
        ),
        GoRoute(
          path: "create",
          name: RouteNames.createMutualFund,
          builder: (context, state) {
            return const CreateMutualFundScreen();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.ppfDashboard,
      name: RouteNames.ppfDashboard,
      builder: (context, state) {
        return const PPFDashboardScreen();
      },
      routes: [
        GoRoute(
          path: "create",
          name: RouteNames.createPPF,
          builder: (context, state) {
            return const CreatePPFScreen();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.jewelryValuation,
      name: RouteNames.jewelryValuation,
      builder: (context, state) {
        return const JewelryValuationScreen();
      },
    ),
  ],
);
