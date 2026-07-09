import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../domain/entities/order.dart';
import '../../../../domain/entities/vendor.dart';
import '../../../../domain/entities/user.dart';
import '../../../../injection.dart';
import '../../../../domain/repositories/order_repository.dart';
import '../../../../domain/repositories/vendor_repository.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../widgets/common/app_card.dart';
import '../../../widgets/common/loading_widget.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({super.key});

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Order> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final vendorRepository = getIt<VendorRepository>();
      final orderRepository = getIt<OrderRepository>();
      final vendor = await _resolveVendor(vendorRepository, authState.user);
      final orders = vendor != null
          ? await orderRepository.getVendorOrders(vendor.id)
          : <Order>[];
      if (mounted) {
        setState(() {
          _orders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<Vendor?> _resolveVendor(VendorRepository vendorRepository, User user) async {
    final byUserId = await vendorRepository.getVendorByUserId(user.id);
    if (byUserId != null) return byUserId;

    final byEmail = await vendorRepository.getVendorByEmail(user.email);
    if (byEmail != null) return byEmail;

    final businessName = user.fullName.trim().isEmpty ? 'My Store' : user.fullName.trim();
    return vendorRepository.createVendor(
      userId: user.id,
      businessName: businessName,
      description: byEmail?.description ?? '',
      address: byEmail?.address ?? '',
      phone: byEmail?.phone ?? '',
      email: user.email,
    );
  }

  List<Order> _getFilteredOrders() {
    switch (_tabController.index) {
      case 0:
        return _orders.where((o) => o.status == OrderStatus.pending).toList();
      case 1:
        return _orders.where((o) => o.status == OrderStatus.confirmed || o.status == OrderStatus.preparing).toList();
      case 2:
        return _orders.where((o) => o.status == OrderStatus.ready).toList();
      case 3:
        return _orders.where((o) => o.status == OrderStatus.completed || o.status == OrderStatus.pickedUp).toList();
      default:
        return _orders;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Orders'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'New'),
            Tab(text: 'Preparing'),
            Tab(text: 'Ready'),
            Tab(text: 'Completed'),
          ],
          onTap: (_) => setState(() {}),
        ),
      ),
      body: _isLoading
          ? Center(child: LoadingWidget())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersList(),
                _buildOrdersList(),
                _buildOrdersList(),
                _buildOrdersList(),
              ],
            ),
    );
  }

  Widget _buildOrdersList() {
    final filteredOrders = _getFilteredOrders();

    if (filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_rounded, size: 56, color: AppColors.textHint),
            const SizedBox(height: 12),
            Text(
              'No orders in this category',
              style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          final order = filteredOrders[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              onTap: () => context.push('/vendor/order-detail/${order.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          Formatters.formatOrderId(order.id),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      _buildStatusChip(order.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${order.items.length} items',
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                      Text(
                        Formatters.formatCurrency(order.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/vendor/order-detail/${order.id}'),
                          child: const Text('View Details'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (order.status == OrderStatus.pending)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _updateOrderStatus(order.id, OrderStatus.confirmed),
                            child: const Text('Accept'),
                          ),
                        ),
                      if (order.status == OrderStatus.confirmed)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _updateOrderStatus(order.id, OrderStatus.preparing),
                            child: const Text('Start'),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    Color color;
    String text;

    switch (status) {
      case OrderStatus.pending:
        color = AppColors.warning;
        text = 'New';
        break;
      case OrderStatus.confirmed:
        color = AppColors.info;
        text = 'Confirmed';
        break;
      case OrderStatus.preparing:
        color = AppColors.secondary;
        text = 'Preparing';
        break;
      case OrderStatus.ready:
        color = AppColors.success;
        text = 'Ready';
        break;
      default:
        color = AppColors.textSecondary;
        text = 'Completed';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _updateOrderStatus(String orderId, OrderStatus status) async {
    final orderRepository = getIt<OrderRepository>();
    await orderRepository.updateOrderStatus(orderId, status);
    _loadOrders();
  }
}
