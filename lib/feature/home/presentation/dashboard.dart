import 'package:flutter/material.dart';
import 'package:secure_wallet_pro_frontend/shared/widgets/custom_buttons.dart';
import '../../../shared/widgets/charts/common_pie_chart.dart';
import '../../fd/presentation/fd_dashboard_screen.dart';
import '../../rd/presentation/rd_dashboard_screen.dart';
import 'dart:math' as math;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  static const _kAnimDuration = Duration(milliseconds: 250);
  static const _kCurve = Curves.easeInOut;
  
  // Performance optimization - keep alive to prevent rebuilds
  @override
  bool get wantKeepAlive => true;
  
  // Responsive breakpoints
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 900;
  static const double _desktopBreakpoint = 1200;
  final dummyData = [
    PieData(value: 40, label: "Stocks", color: Colors.blue),
    PieData(value: 30, label: "Mutual Funds", color: Colors.green),
    PieData(value: 15, label: "Fixed Deposits", color: Colors.orange),
    PieData(value: 15, label: "Gold", color: Colors.amber),
  ];

  bool showChart = false;
  bool showInvestment = false;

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
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            Text(
              "Anand Patel",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primaryContainer,
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.notifications_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(Icons.person_rounded, color: colorScheme.onPrimary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(), // Better scrolling feel
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [
                // Portfolio Summary Card
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primaryContainer,
                        colorScheme.secondaryContainer,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.shadow.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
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
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: colorScheme.onPrimaryContainer,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  SizedBox(height: 8),
                                  AnimatedSwitcher(
                                    duration: _kAnimDuration,
                                    child: Text(
                                      showInvestment
                                          ? "₹ 12,45,678"
                                          : "••••••••",
                                      key: ValueKey(showInvestment),
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                            color:
                                                colorScheme.onPrimaryContainer,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.trending_up,
                                        color: Colors.green,
                                        size: 16,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        "+12.5% (₹15,678)",
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                CommonAppButton(
                                  width: 48,
                                  type: CommonButtonType.icon,
                                  icon: showInvestment
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  onPressed: () {
                                    setState(() {
                                      showInvestment = !showInvestment;
                                    });
                                  },
                                  isActive: showInvestment,
                                ),
                                SizedBox(height: 12),
                                CommonAppButton(
                                  width: 48,
                                  type: CommonButtonType.icon,
                                  icon: Icons.bar_chart,
                                  onPressed: () {
                                    setState(() {
                                      showChart = !showChart;
                                    });
                                  },
                                  isActive: showChart,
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
                                  margin: EdgeInsets.only(top: 20),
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
                ),

                // Quick Actions
                _buildQuickActions(theme, colorScheme, screenWidth),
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
                    {'icon': Icons.diamond, 'title': 'Gold'},
                    {'icon': Icons.currency_bitcoin_outlined, 'title': 'Crypto'},
                  ],
                  showInvestment,
                ),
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

  // Quick Actions Widget
  Widget _buildQuickActions(ThemeData theme, ColorScheme colorScheme, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Quick Actions",
          Icons.flash_on,
          theme,
          colorScheme,
        ),
        SizedBox(height: 12),
        screenWidth < _mobileBreakpoint
            ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          "Add Money",
                          Icons.add_circle_outline,
                          colorScheme.primary,
                          () {},
                          theme,
                          colorScheme,
                          colorScheme.onPrimary,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickActionButton(
                          "Transfer",
                          Icons.swap_horiz,
                          colorScheme.secondary,
                          () {},
                          theme,
                          colorScheme,
                          colorScheme.onSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: _buildQuickActionButton(
                      "Invest",
                      Icons.trending_up,
                      colorScheme.tertiary,
                      () {},
                      theme,
                      colorScheme,
                      colorScheme.onTertiary,
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _buildQuickActionButton(
                      "Add Money",
                      Icons.add_circle_outline,
                      colorScheme.primary,
                      () {},
                      theme,
                      colorScheme,
                      colorScheme.onPrimary,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickActionButton(
                      "Transfer",
                      Icons.swap_horiz,
                      colorScheme.secondary,
                      () {},
                      theme,
                      colorScheme,
                      colorScheme.onSecondary,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickActionButton(
                      "Invest",
                      Icons.trending_up,
                      colorScheme.tertiary,
                      () {},
                      theme,
                      colorScheme,
                      colorScheme.onTertiary,
                    ),
                  ),
                ],
              ),
      ],
    );
  }

  // Quick Action Button Widget
  Widget _buildQuickActionButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    ThemeData theme,
    ColorScheme colorScheme,
    Color iconColor,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
      },
      child: Container(
        height: 140,
        width: cardWidth ?? 160,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.surfaceContainerHighest,
              colorScheme.surfaceContainerHigh,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: colorScheme.primary),
              ),
              SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 4),
              AnimatedSwitcher(
                duration: Duration(milliseconds: 250),
                child: Text(
                  showAmount ? "₹${(index + 1) * 25000}" : "••••••",
                  key: ValueKey(showAmount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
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
