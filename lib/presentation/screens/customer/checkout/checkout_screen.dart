import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../domain/entities/restaurant.dart';
import '../../../blocs/cart/cart_bloc.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../blocs/restaurant/restaurant_bloc.dart';
import '../../../blocs/order/order_bloc.dart';
import '../../../widgets/common/app_button.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.checkout,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderCreated) {
            context.go('/order-confirmation/${state.order.id}');
          } else if (state is OrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartLoaded) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order Summary
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Order Summary',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ...state.cart.items.map((item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceVariant,
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              '${item.quantity}x',
                                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(child: Text(item.menuItem.name)),
                                          Text(Formatters.formatCurrency(item.totalPrice)),
                                        ],
                                      ),
                                    )),
                                const SizedBox(height: 8),
                                Container(height: 1, color: AppColors.divider),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(AppStrings.subtotal, style: TextStyle(fontWeight: FontWeight.w500)),
                                    Text(Formatters.formatCurrency(state.cart.subtotal)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(AppStrings.tax, style: TextStyle(fontWeight: FontWeight.w500)),
                                    Text(Formatters.formatCurrency(state.cart.tax)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(AppStrings.deliveryFee, style: TextStyle(fontWeight: FontWeight.w500)),
                                    Text(
                                      Formatters.formatCurrency(state.cart.deliveryFee),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(height: 1, color: AppColors.divider),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      AppStrings.total,
                                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                                    ),
                                    Text(
                                      Formatters.formatCurrency(state.cart.total),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Pickup Info
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.access_time_rounded, color: AppColors.primary, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Pickup Information',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Icon(Icons.store_rounded, size: 20, color: AppColors.textSecondary),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _resolveRestaurantName(context),
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.info_outline_rounded, size: 18, color: AppColors.textSecondary),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        'Pay with cash when you pick up your order',
                                        style: TextStyle(color: AppColors.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textPrimary.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: BlocBuilder<OrderBloc, OrderState>(
                        builder: (context, orderState) {
                          return AppButton(
                            text: 'Place Order',
                            isLoading: orderState is OrderLoading,
                            onPressed: () => _placeOrder(context, state),
                            width: double.infinity,
                            icon: Icons.shopping_bag_rounded,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            }
            return const Center(child: Text('No items in cart'));
          },
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context, CartLoaded cartState) {
    final authState = context.read<AuthBloc>().state;
    final restaurantState = context.read<RestaurantBloc>().state;

    if (authState is! AuthAuthenticated || restaurantState is! RestaurantsLoaded) {
      return;
    }

    final restaurant = _resolveRestaurant(restaurantState, cartState.cart.restaurantId);
    if (restaurant == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add items from a restaurant before checkout'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (restaurant.id != cartState.cart.restaurantId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please checkout from the selected restaurant'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<OrderBloc>().add(CreateOrder(
          userId: authState.user.id,
          vendorId: restaurant.vendorId ?? '',
          restaurantId: restaurant.id,
          restaurantName: restaurant.name,
          cart: cartState.cart,
          pickupDate: DateTime.now(),
          pickupTime: DateTime.now(),
          paymentMethod: 'cash',
        ));
  }

  String _resolveRestaurantName(BuildContext context) {
    final restaurantState = context.read<RestaurantBloc>().state;
    if (restaurantState is RestaurantsLoaded) {
      final cartState = context.read<CartBloc>().state;
      final restaurantId = cartState is CartLoaded ? cartState.cart.restaurantId : null;
      final restaurant = _resolveRestaurant(restaurantState, restaurantId);
      return restaurant?.name ?? 'Pickup at restaurant';
    }
    return 'Pickup at restaurant';
  }

  Restaurant? _resolveRestaurant(RestaurantsLoaded state, String? cartRestaurantId) {
    if (state.selectedRestaurant != null) return state.selectedRestaurant;
    if (cartRestaurantId != null && cartRestaurantId.isNotEmpty) {
      try {
        return state.restaurants.firstWhere((r) => r.id == cartRestaurantId);
      } on StateError {
        // fall through
      }
    }
    if (state.restaurants.isNotEmpty) return state.restaurants.first;
    return null;
  }
}
