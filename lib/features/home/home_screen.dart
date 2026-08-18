import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../repositories/bill_repository.dart';
import '../../repositories/customer_repository.dart';
import 'widgets/paint_shop_logo.dart';
import 'widgets/large_action_card.dart';
import 'widgets/small_action_card.dart';
import '../voice_bill/voice_bill_screen.dart';
import '../history/bill_history_screen.dart';
import '../customers/customers_screen.dart';
import '../settings/settings_screen.dart';

/// The main home dashboard screen of the PaintShop application.
///
/// Features live metrics (Today's Earnings, Outstanding Dues, Active Customers),
/// the primary "New Voice Bill" action, and quick navigation cards.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _todayRevenue = 0.0;
  double _totalOutstanding = 0.0;
  int _totalBills = 0;
  int _totalCustomers = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final stats = await BillRepository.fetchDashboardStats();
      final customers = await CustomerRepository.fetchCustomers();

      if (mounted) {
        setState(() {
          _todayRevenue = (stats['todayRevenue'] as num?)?.toDouble() ?? 0.0;
          _totalOutstanding = (stats['totalOutstanding'] as num?)?.toDouble() ?? 0.0;
          _totalBills = (stats['totalBills'] as int?) ?? 0;
          _totalCustomers = customers.length;
          _isLoadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingStats = false);
      }
    }
  }

  void _navigateTo(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    _fetchStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchStats,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // ── PaintShop Logo ──
                const PaintShopLogo(),

                const SizedBox(height: 8),

                // ── Welcome Heading ──
                const Text(
                  'PaintShop Dashboard',
                  style: AppTextStyles.welcomeHeading,
                ),
                const SizedBox(height: 4),
                const Text(
                  'AI Voice Billing & Workshop Management',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 20),

                // ── Live Stats Cards Row ──
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: "Today's Sales",
                        value: _isLoadingStats ? '...' : 'Rs ${_todayRevenue.toStringAsFixed(0)}',
                        icon: Icons.payments_outlined,
                        color: AppColors.primary,
                        bgColor: AppColors.primarySurface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Due (Baqaya)',
                        value: _isLoadingStats ? '...' : 'Rs ${_totalOutstanding.toStringAsFixed(0)}',
                        icon: Icons.account_balance_wallet_outlined,
                        color: AppColors.warning,
                        bgColor: AppColors.warningLight,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ── Sub-metrics Row ──
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt_long_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Total Bills: ${_isLoadingStats ? '...' : _totalBills}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.groups_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Customers: ${_isLoadingStats ? '...' : _totalCustomers}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Primary Action: New Voice Bill Card ──
                LargeActionCard(
                  icon: Icons.mic_none_rounded,
                  label: 'New Voice Bill',
                  onTap: () => _navigateTo(const VoiceBillScreen()),
                ),

                const SizedBox(height: 20),

                // ── Secondary Action Cards Row ──
                Row(
                  children: [
                    SmallActionCard(
                      icon: Icons.receipt_long_outlined,
                      label: 'Bill History',
                      onTap: () => _navigateTo(const BillHistoryScreen()),
                    ),
                    const SizedBox(width: 10),
                    SmallActionCard(
                      icon: Icons.groups_outlined,
                      label: 'Customers',
                      onTap: () => _navigateTo(const CustomersScreen()),
                    ),
                    const SizedBox(width: 10),
                    SmallActionCard(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () => _navigateTo(const SettingsScreen()),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                ),
              ),
              CircleAvatar(
                radius: 16,
                backgroundColor: bgColor,
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}
