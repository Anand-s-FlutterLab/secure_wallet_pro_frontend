import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/charts/common_pie_chart.dart';
import '../../fd/presentation/fd_dashboard_screen.dart';
import '../../rd/presentation/rd_dashboard_screen.dart';
import '../../nsc/presentation/nsc_dashboard_screen.dart';
import '../../stock/presentation/stock_dashboard_screen.dart';
import '../../ppf/presentation/ppf_dashboard_screen.dart';
import '../../crypto/presentation/crypto_dashboard_screen.dart';
import '../../../route/route_names.dart';
import '../data/services/dashboard_api_service.dart';
import '../domain/models/dashboard_analytics_model.dart';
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

  late final DashboardApiService _dashboardApiService;
  DashboardAnalyticsModel? _dashboardAnalytics;
  bool _isDashboardAnalyticsLoading = false;
  String? _dashboardAnalyticsError;

  final List<Color> _categoryPalette = const [
    Color(0xFF4A90E2),
    Color(0xFF7ED321),
    Color(0xFFFFA726),
    Color(0xFFFF6F61),
    Color(0xFFAB47BC),
    Color(0xFF26A69A),
    Color(0xFFEF5350),
    Color(0xFF5C6BC0),
  ];

  bool showChart = false;
  bool showInvestment = false;
  
  @override
  void initState() {
    super.initState();
    _dashboardApiService = DashboardApiService();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
    _fetchDashboardAnalytics();
  }
  
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchDashboardAnalytics() async {
    setState(() {
      if (_dashboardAnalytics == null) {
        _isDashboardAnalyticsLoading = true;
      }
      _dashboardAnalyticsError = null;
    });
    try {
      final analytics = await _dashboardApiService.getDashboardAnalytics();
      if (!mounted) return;
      setState(() {
        _dashboardAnalytics = analytics;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _dashboardAnalyticsError = error.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isDashboardAnalyticsLoading = false;
      });
    }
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

                    // Money by Category Section
                    _buildSectionHeader(
                      "Money by Category",
                      Icons.pie_chart_outline,
                      theme,
                      colorScheme,
                    ),
                    _buildMoneyByCategorySection(theme, colorScheme, context),
                    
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
    final chartData = _buildMoneyCategoryPieData();
    final isChartLoading = _isDashboardAnalyticsLoading && chartData.isEmpty;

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
                          child: isChartLoading
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                )
                              : chartData.isEmpty
                                  ? Center(
                                      child: Text(
                                        "No allocation data yet",
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onPrimaryContainer
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                    )
                                  : CustomPieChart(
                                      key: ValueKey<String>(
                                        chartData
                                            .map(
                                              (e) =>
                                                  "${e.label}-${e.value.toStringAsFixed(1)}",
                                            )
                                            .join("|"),
                                      ),
                                      data: chartData,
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

  List<PieData> _buildMoneyCategoryPieData() {
    final categories = _dashboardAnalytics?.moneyByCategory ?? [];
    if (categories.isEmpty) return [];

    return List<PieData>.generate(
      categories.length,
      (index) {
        final category = categories[index];
        final color = _categoryPalette[index % _categoryPalette.length];
        return PieData(
          value: category.allocationPercent,
          label: category.categoryName,
          color: color,
        );
      },
    );
  }

  Widget _buildMoneyByCategorySection(
    ThemeData theme,
    ColorScheme colorScheme,
    BuildContext context,
  ) {
    final categories = _dashboardAnalytics?.moneyByCategory ?? [];
    final isInitialLoading = _isDashboardAnalyticsLoading && categories.isEmpty;
    final hasError = _dashboardAnalyticsError != null;

    BoxDecoration decoration = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colorScheme.surfaceContainerHighest,
          colorScheme.surfaceContainerHigh,
        ],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: colorScheme.primary.withValues(alpha: 0.15),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: colorScheme.primary.withValues(alpha: 0.08),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );

    Widget buildLegend() {
      final screenWidth = MediaQuery.of(context).size.width;
      final legendWidth = screenWidth < _mobileBreakpoint
          ? math.max(screenWidth - 56, 160.0)
          : screenWidth < _tabletBreakpoint
              ? math.max((screenWidth / 2) - 40, 180.0)
              : 220.0;

      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: List.generate(categories.length, (index) {
          final category = categories[index];
          final color = _categoryPalette[index % _categoryPalette.length];
          return Container(
            width: legendWidth,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: colorScheme.surface.withValues(alpha: 0.8),
              border: Border.all(
                color: color.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category.categoryName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      "${category.allocationPercent.toStringAsFixed(1)}%",
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
                Text(
                  CurrencyFormatter.format(category.totalAmount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  "${category.investmentsCount} holdings",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }),
      );
    }

    Widget buildStateContent() {
      if (isInitialLoading) {
        return SizedBox(
          height: 200,
          child: Center(
            child: CircularProgressIndicator(
              color: colorScheme.primary,
            ),
          ),
        );
      }

      if (categories.isEmpty) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(
              Icons.pie_chart_outline,
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              size: 40,
            ),
            Text(
              "No investment data yet",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              "Add your investments to view allocation insights by category.",
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            if (hasError)
              Text(
                "We couldn’t refresh the data. Please try again.",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            TextButton.icon(
              onPressed: _fetchDashboardAnalytics,
              icon: const Icon(Icons.refresh),
              label: const Text("Refresh data"),
            ),
          ],
        );
      }

      final pieData = _buildMoneyCategoryPieData();
      return Column(
        spacing: 16,
        children: [
          SizedBox(
            height: 240,
            child: pieData.isEmpty
                ? Center(
                    child: Text(
                      "Allocation data unavailable",
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : CustomPieChart(
                    data: pieData,
                    radius: 90,
                    centerSpaceRadius: 50,
                  ),
          ),
          buildLegend(),
          if (hasError)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: _fetchDashboardAnalytics,
                icon: Icon(
                  Icons.error_outline,
                  color: colorScheme.error,
                ),
                label: Text(
                  "Some data may be outdated. Tap to refresh.",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: decoration,
      child: buildStateContent(),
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
