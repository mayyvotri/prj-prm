import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../../domain/repositories/order_repository.dart';
import '../../../../domain/repositories/vendor_repository.dart';
import '../../../../domain/repositories/user_repository.dart';
import '../../../widgets/common/loading_widget.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _totalUsers = 0;
  int _totalVendors = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0;
  int _pendingOrders = 0;
  int _todayOrders = 0;
  int _completedOrders = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _recentActivities = [];
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) _loadDashboardData();
    });
  }

  Future<void> _loadDashboardData() async {
    try {
      final userRepo = getIt<UserRepository>();
      final vendorRepo = getIt<VendorRepository>();
      final orderRepo = getIt<OrderRepository>();

      final users = await userRepo.getAllUsers();
      final vendors = await vendorRepo.getAllVendors();
      final orders = await orderRepo.getAllOrders();

      // Calculate stats
      final totalRevenue = orders.fold(0.0, (sum, order) => sum + order.total);
      final pendingOrders = orders.where((o) => o.status.name == 'pending').length;
      
      // Today's orders
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayOrders = orders.where((o) => o.createdAt.isAfter(todayStart)).length;
      final completedOrders = orders.where((o) => o.status.name == 'completed').length;

      // Recent activities (last 5 orders)
      final recentOrders = orders.take(5).toList();
      final activities = recentOrders.map((order) {
        return {
          'user': 'Order #${order.id.substring(0, 8).toUpperCase()}',
          'time': _formatTimeAgo(order.createdAt),
          'icon': Icons.receipt,
          'status': order.status.name,
        };
      }).toList();

      if (mounted) {
        setState(() {
          _totalUsers = users.length;
          _totalVendors = vendors.length;
          _totalOrders = orders.length;
          _totalRevenue = totalRevenue;
          _pendingOrders = pendingOrders;
          _todayOrders = todayOrders;
          _completedOrders = completedOrders;
          _recentActivities = activities;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return Formatters.formatDateTime(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: LoadingWidget());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Admin Dashboard',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            if (state is AuthAuthenticated) {
                              return Text(
                                'Welcome, ${state.user.fullName}',
                                style: const TextStyle(color: AppColors.textSecondary),
                              );
                            }
                            return const Text('Admin');
                          },
                        ),
                      ],
                    ),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppColors.warmGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.surface,
                          child: Icon(
                            Icons.admin_panel_settings_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stats Grid
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Users', '$_totalUsers', Icons.people_rounded, AppColors.info)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Total Vendors', '$_totalVendors', Icons.store_rounded, AppColors.success)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Orders', '$_totalOrders', Icons.receipt_long_rounded, AppColors.warning)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Revenue', Formatters.formatCurrency(_totalRevenue), Icons.attach_money_rounded, AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 24),

                // Quick Stats
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.surface,
                        AppColors.secondaryLight,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Today\'s Overview',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildQuickStat('Today', '$_todayOrders', AppColors.primary),
                          _buildQuickStat('Pending', '$_pendingOrders', AppColors.warning),
                          _buildQuickStat('Completed', '$_completedOrders', AppColors.success),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Activity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Activity',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 20),
                      onPressed: _loadDashboardData,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_recentActivities.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'No recent activity',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ...List.generate(_recentActivities.length, (index) => _buildActivityItem(index)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(int index) {
    final activity = _recentActivities[index];

    Color iconColor;
    switch (activity['status']) {
      case 'completed':
        iconColor = AppColors.success;
        break;
      case 'pending':
        iconColor = AppColors.warning;
        break;
      case 'cancelled':
        iconColor = AppColors.error;
        break;
      default:
        iconColor = AppColors.primary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              activity['icon'] as IconData,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['user'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  activity['time'] as String,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              activity['status'].toString().toUpperCase(),
              style: TextStyle(
                color: iconColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
