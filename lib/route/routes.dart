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
import 'package:secure_wallet_pro_frontend/feature/jewelry/presentation/jewelry_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/jewelry/presentation/jewelry_detail_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/jewelry/presentation/create_jewelry_item_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/donation/presentation/donation_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/donation/presentation/donation_details_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/donation/presentation/create_donation_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/donation/presentation/salary_settings_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/bank_account/presentation/bank_account_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/bank_account/presentation/bank_account_detail_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/bank_account/presentation/create_bank_account_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/credit_card/presentation/credit_card_dashboard_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/credit_card/presentation/credit_card_detail_screen.dart';
import 'package:secure_wallet_pro_frontend/feature/credit_card/presentation/create_credit_card_screen.dart';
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
    GoRoute(
      path: RouteNames.jewelryDashboard,
      name: RouteNames.jewelryDashboard,
      builder: (context, state) {
        return const JewelryDashboardScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.jewelryDetails,
          name: RouteNames.jewelryDetails,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return JewelryDetailScreen(jewelryItemId: id);
          },
        ),
        GoRoute(
          path: "create",
          name: RouteNames.createJewelry,
          builder: (context, state) {
            return const CreateJewelryItemScreen();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.donationDashboard,
      name: RouteNames.donationDashboard,
      builder: (context, state) {
        return const DonationDashboardScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.donationDetails,
          name: RouteNames.donationDetails,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return DonationDetailsScreen(donationId: id);
          },
        ),
        GoRoute(
          path: "create",
          name: RouteNames.createDonation,
          builder: (context, state) {
            return const CreateDonationScreen();
          },
        ),
        GoRoute(
          path: RouteNames.salarySettings,
          name: RouteNames.salarySettings,
          builder: (context, state) {
            return const SalarySettingsScreen();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.bankAccountDashboard,
      name: RouteNames.bankAccountDashboard,
      builder: (context, state) {
        return const BankAccountDashboardScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.bankAccountDetails,
          name: RouteNames.bankAccountDetails,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return BankAccountDetailScreen(accountId: id);
          },
        ),
        GoRoute(
          path: "create",
          name: RouteNames.createBankAccount,
          builder: (context, state) {
            return const CreateBankAccountScreen();
          },
        ),
      ],
    ),
    GoRoute(
      path: RouteNames.creditCardDashboard,
      name: RouteNames.creditCardDashboard,
      builder: (context, state) {
        return const CreditCardDashboardScreen();
      },
      routes: [
        GoRoute(
          path: RouteNames.creditCardDetails,
          name: RouteNames.creditCardDetails,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return CreditCardDetailScreen(cardId: id);
          },
        ),
        GoRoute(
          path: "create",
          name: RouteNames.createCreditCard,
          builder: (context, state) {
            return const CreateCreditCardScreen();
          },
        ),
      ],
    ),
  ],
);
