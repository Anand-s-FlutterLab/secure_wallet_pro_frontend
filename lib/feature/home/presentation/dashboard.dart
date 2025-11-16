import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/charts/common_pie_chart.dart';
import '../../fd/presentation/fd_dashboard_screen.dart';
import '../../rd/presentation/rd_dashboard_screen.dart';
import '../../nsc/presentation/nsc_dashboard_screen.dart';
import '../../stock/presentation/stock_dashboard_screen.dart';
import '../../ppf/presentation/ppf_dashboard_screen.dart';
import '../../crypto/presentation/crypto_dashboard_screen.dart';
import '../../../route/route_names.dart';
import 'dart:math' as math;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  static const _kAnimDuration = Duration(milliseconds: 300);
  static const _kCurve = Curves.easeInOut;
  
  // Performance optimization - keep alive to prevent rebuilds
  @override
  bool get wantKeepAlive => true;
  
  // Responsive breakpoints
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 900;
  static const double _desktopBreakpoint = 1200;
  
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  final dummyData = [
    PieData(value: 40, label: "Stocks", color: Colors.blue),
    PieData(value: 30, label: "Mutual Funds", color: Colors.green),
    PieData(value: 15, label: "Fixed Deposits", color: Colors.orange),
    PieData(value: 15, label: "Gold", color: Colors.amber),
  ];

  bool showChart = false;
  bool showInvestment = false;
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
  }
  
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // Get responsive dimensions
  double _getCardWidth(double screenWidth) {
    if (screenWidth < _mobileBreakpoint) {
      return (screenWidth - 47) / 2; // 2 cards per row on mobile
    } else if (screenWidth < _tabletBreakpoint) {
      return (screenWidth - 63) / 3; // 3 cards per row on tablet
    } else {
      return (screenWidth - 79) / 4; // 4 cards per row on desktop
    }
  }
  
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth < _mobileBreakpoint) {
      return 2;
    } else if (screenWidth < _tabletBreakpoint) {
      return 3;
    } else {
      return 4;
    }
  }
  
  double _getHorizontalPadding(double screenWidth) {
    if (screenWidth < _mobileBreakpoint) {
      return 16;
    } else if (screenWidth < _tabletBreakpoint) {
      return 24;
    } else {
      return math.max(32, (screenWidth - _desktopBreakpoint) / 2 + 32);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final horizontalPadding = _getHorizontalPadding(screenWidth);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildModernAppBar(theme, colorScheme),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surface,
              colorScheme.surfaceContainerLow,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 24,
                  children: [
                    // Modern Greeting Section
                    _buildGreetingSection(theme, colorScheme),
                    
                    // Premium Portfolio Card
                    _buildPremiumPortfolioCard(theme, colorScheme),

                    // Quick Actions with Modern Design
                    _buildModernQuickActions(theme, colorScheme, screenWidth),
                    
                    // Investments Section
                    _buildSectionHeader(
                      "Investments",
                      Icons.trending_up,
                      theme,
                      colorScheme,
                    ),
                    _buildInvestmentGrid(
                      theme,
                      screenWidth,
                      [
                        {'icon': Icons.account_balance, 'title': 'Fixed Deposits'},
                        {'icon': Icons.calendar_month, 'title': 'Recurring Deposits'},
                        {'icon': Icons.workspace_premium, 'title': 'NSCs'},
                        {'icon': Icons.elderly, 'title': 'PPF'},
                        {'icon': Icons.trending_up, 'title': 'Stocks'},
                        {'icon': Icons.pie_chart, 'title': 'Mutual Funds'},
                        {'icon': Icons.diamond, 'title': 'Jewelry'},
                        {'icon': Icons.currency_bitcoin_outlined, 'title': 'Crypto'},
                      ],
                      showInvestment,
                    ),
                    
                    // Money & Payments Section
                    _buildSectionHeader(
                      "Money & Payments",
                      Icons.account_balance_wallet,
                      theme,
                      colorScheme,
                    ),
                    _buildInvestmentGrid(
                      theme,
                      screenWidth,
                      [
                        {'icon': Icons.account_balance_wallet, 'title': 'Bank Accounts'},
                        {'icon': Icons.credit_card, 'title': 'Cards'},
                        {'icon': Icons.receipt_long, 'title': 'Expense Tracking'},
                        {'icon': Icons.volunteer_activism, 'title': 'Donations'},
                      ],
                      showInvestment,
                    ),
                    
                    // Documents & Insights Section
                    _buildSectionHeader(
                      "Documents & Insights",
                      Icons.insights,
                      theme,
                      colorScheme,
                    ),
                    _buildInvestmentGrid(
                      theme,
                      screenWidth,
                      [
                        {'icon': Icons.description, 'title': 'Documents'},
                        {'icon': Icons.insights, 'title': 'AI Insights'},
                      ],
                      showInvestment,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  // Modern AppBar with glassmorphism effect
  PreferredSizeWidget _buildModernAppBar(ThemeData theme, ColorScheme colorScheme) {
    return AppBar(
      elevation: 0,
      backgroundColor: colorScheme.surface.withValues(alpha: 0.9),
      surfaceTintColor: colorScheme.surfaceTint,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getGreeting(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "Anand Patel",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
      actions: [
        ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
          ),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primaryContainer,
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.notifications_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
          ),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.person_rounded,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  // Greeting section with modern design
  Widget _buildGreetingSection(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withValues(alpha: 0.5),
            colorScheme.secondaryContainer.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome Back! 👋",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Your portfolio looks great today",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.trending_up,
              color: colorScheme.primary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
  
  // Premium portfolio card with advanced design
  Widget _buildPremiumPortfolioCard(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: colorScheme.secondary.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, 16),
            spreadRadius: 4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Portfolio Value",
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: _kAnimDuration,
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: Text(
                          showInvestment ? "₹ 12,45,678" : "••••••••",
                          key: ValueKey(showInvestment),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.trending_up,
                              color: Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "+12.5% (₹15,678)",
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    _buildIconButtonModern(
                      icon: showInvestment
                          ? Icons.visibility
                          : Icons.visibility_off,
                      isActive: showInvestment,
                      onPressed: () {
                        setState(() {
                          showInvestment = !showInvestment;
                        });
                      },
                      colorScheme: colorScheme,
                      theme: theme,
                    ),
                    const SizedBox(height: 12),
                    _buildIconButtonModern(
                      icon: Icons.bar_chart,
                      isActive: showChart,
                      onPressed: () {
                        setState(() {
                          showChart = !showChart;
                        });
                      },
                      colorScheme: colorScheme,
                      theme: theme,
                    ),
                  ],
                ),
              ],
            ),
            AnimatedSize(
              duration: _kAnimDuration,
              curve: _kCurve,
              alignment: Alignment.topCenter,
              child: showChart
                  ? Container(
                      margin: const EdgeInsets.only(top: 24),
                      height: 250,
                      child: RepaintBoundary(
                        child: AnimatedSwitcher(
                          duration: _kAnimDuration,
                          switchInCurve: _kCurve,
                          switchOutCurve: _kCurve,
                          child: CustomPieChart(
                            key: ValueKey<bool>(showChart),
                            data: dummyData,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
  
  // Modern icon button with glass effect
  Widget _buildIconButtonModern({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    required ColorScheme colorScheme,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: _kAnimDuration,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isActive
              ? colorScheme.onPrimaryContainer.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? colorScheme.onPrimaryContainer.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: colorScheme.onPrimaryContainer.withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Icon(
          icon,
          color: colorScheme.onPrimaryContainer,
          size: 24,
        ),
      ),
    );
  }
  
  // Modern quick actions section
  Widget _buildModernQuickActions(
    ThemeData theme,
    ColorScheme colorScheme,
    double screenWidth,
  ) {
    final isMobile = screenWidth < _mobileBreakpoint;
    final buttons = [
      ('Add Money', Icons.add_circle_outline, colorScheme.primary),
      ('Transfer', Icons.swap_horiz, colorScheme.secondary),
      ('Invest', Icons.trending_up, colorScheme.tertiary),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Quick Actions",
          Icons.flash_on,
          theme,
          colorScheme,
        ),
        const SizedBox(height: 16),
        isMobile
            ? Column(
                spacing: 12,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: _buildModernActionButton(
                          buttons[0].$1,
                          buttons[0].$2,
                          buttons[0].$3,
                          () {},
                          theme,
                          colorScheme,
                        ),
                      ),
                      Expanded(
                        child: _buildModernActionButton(
                          buttons[1].$1,
                          buttons[1].$2,
                          buttons[1].$3,
                          () {},
                          theme,
                          colorScheme,
                        ),
                      ),
                    ],
                  ),
                  _buildModernActionButton(
                    buttons[2].$1,
                    buttons[2].$2,
                    buttons[2].$3,
                    () {},
                    theme,
                    colorScheme,
                  ),
                ],
              )
            : Row(
                spacing: 12,
                children: buttons
                    .map(
                      (btn) => Expanded(
                        child: _buildModernActionButton(
                          btn.$1,
                          btn.$2,
                          btn.$3,
                          () {},
                          theme,
                          colorScheme,
                        ),
                      ),
                    )
                    .toList(),
              ),
      ],
    );
  }
  
  // Modern action button
  Widget _buildModernActionButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.15),
              color.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 1),
                    color.withValues(alpha: 0.8),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Responsive Investment Grid
  Widget _buildInvestmentGrid(
    ThemeData theme,
    double screenWidth,
    List<Map<String, dynamic>> items,
    bool showAmount,
  ) {
    final cardWidth = _getCardWidth(screenWidth);
    final crossAxisCount = _getCrossAxisCount(screenWidth);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: cardWidth / 140, // Maintain aspect ratio
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildInvestmentContainerWithInvestment(
          theme,
          item['icon'] as IconData,
          item['title'] as String,
          index,
          showAmount: showAmount,
          cardWidth: cardWidth,
          context: context,
        );
      },
    );
  }


  // Section Header Widget
  Widget _buildSectionHeader(
    String title,
    IconData icon,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: colorScheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        );
  }
}

Widget _buildInvestmentContainerWithInvestment(
  ThemeData theme,
  IconData icon,
  String title,
  int index, {
  bool showAmount = true,
  double? cardWidth,
  BuildContext? context,
}) {
  final colorScheme = theme.colorScheme;
  
  // Generate a unique color for each card based on index
  final colors = [
    colorScheme.primary,
    colorScheme.secondary,
    colorScheme.tertiary,
    Colors.orange,
    Colors.red,
    Colors.green,
    Colors.purple,
    Colors.teal,
  ];
  final cardColor = colors[index % colors.length];

  return RepaintBoundary(
    child: GestureDetector(
      onTap: () {
        if (context == null) return;
        
        // Navigate to FD Dashboard if Fixed Deposits is tapped
        if (title == 'Fixed Deposits') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FDDashboardScreen(),
            ),
          );
        }
        // Navigate to RD Dashboard if Recurring Deposits is tapped
        else if (title == 'Recurring Deposits') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RDDashboardScreen(),
            ),
          );
        }
        // Navigate to NSC Dashboard if NSCs is tapped
        else if (title == 'NSCs' || title == 'National Savings Certificates') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NSCDashboardScreen(),
            ),
          );
        }
        // Navigate to Stock Dashboard if Stocks is tapped
        else if (title == 'Stocks') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const StockDashboardScreen(),
            ),
          );
        }
        // Navigate to Mutual Fund Dashboard if Mutual Funds is tapped
        else if (title == 'Mutual Funds') {
          context.push(RouteNames.mutualFundDashboard);
        }
        // Navigate to PPF Dashboard if PPF is tapped
        else if (title == 'PPF') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PPFDashboardScreen(),
            ),
          );
        }
        // Navigate to Crypto Dashboard if Crypto is tapped
        else if (title == 'Crypto') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CryptoDashboardScreen(),
            ),
          );
        }
        // Navigate to Jewelry Dashboard if Jewelry is tapped
        else if (title == 'Jewelry') {
          context.push(RouteNames.jewelryDashboard);
        }
        // Navigate to Donation Dashboard if Donations is tapped
        else if (title == 'Donations') {
          context.push(RouteNames.donationDashboard);
        }
        // Navigate to Bank Accounts Dashboard if Bank Accounts is tapped
        else if (title == 'Bank Accounts') {
          context.push(RouteNames.bankAccountDashboard);
        }
        // Navigate to Credit Cards Dashboard if Cards is tapped
        else if (title == 'Cards') {
          context.push(RouteNames.creditCardDashboard);
        }
      },
      child: Container(
        height: 140,
        width: cardWidth ?? 160,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cardColor.withValues(alpha: 0.1),
              cardColor.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: cardColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: cardColor.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cardColor.withValues(alpha: 0.8),
                      cardColor.withValues(alpha: 0.6),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: cardColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Text(
                  showAmount ? "₹${(index + 1) * 25000}" : "••••••",
                  key: ValueKey(showAmount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cardColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
