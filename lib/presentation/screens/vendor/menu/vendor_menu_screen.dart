import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../../../domain/repositories/vendor_repository.dart';
import '../../../../domain/repositories/restaurant_repository.dart';
import '../../../../domain/entities/restaurant.dart';
import '../../../../domain/entities/menu_item.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../widgets/common/app_card.dart';
import '../../../widgets/common/loading_widget.dart';

class VendorMenuScreen extends StatefulWidget {
  const VendorMenuScreen({super.key});

  @override
  State<VendorMenuScreen> createState() => _VendorMenuScreenState();
}

class _VendorMenuScreenState extends State<VendorMenuScreen> {
  List<MenuItem> _menuItems = [];
  List<Restaurant> _restaurants = [];
  Restaurant? _selectedRestaurant;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final vendorRepository = getIt<VendorRepository>();
      final restaurantRepository = getIt<RestaurantRepository>();
      final vendor = await vendorRepository.getVendorByUserId(authState.user.id);

      if (vendor == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final restaurants = await restaurantRepository.getRestaurants();
      final vendorRestaurants = restaurants.where((r) => r.vendorId == vendor.id).toList();

      if (vendorRestaurants.isEmpty) {
        if (mounted) {
          setState(() {
            _restaurants = vendorRestaurants;
            _menuItems = [];
            _isLoading = false;
          });
        }
        return;
      }

      _selectedRestaurant ??= vendorRestaurants.first;
      final menuItems = await restaurantRepository.getMenuItems(_selectedRestaurant!.id);

      if (mounted) {
        setState(() {
          _restaurants = vendorRestaurants;
          _menuItems = menuItems;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changeRestaurant(Restaurant restaurant) async {
    setState(() {
      _selectedRestaurant = restaurant;
      _isLoading = true;
    });
    final restaurantRepository = getIt<RestaurantRepository>();
    final menuItems = await restaurantRepository.getMenuItems(restaurant.id);
    if (mounted) {
      setState(() {
        _menuItems = menuItems;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Menu'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      floatingActionButton: _selectedRestaurant == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/vendor/add-menu-item'),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_rounded, color: AppColors.surface),
              label: const Text('Add Item', style: TextStyle(color: AppColors.surface, fontWeight: FontWeight.w600)),
            ),
      body: _isLoading
          ? const Center(child: LoadingWidget())
          : _restaurants.isEmpty
              ? _buildEmptyState(
                  icon: Icons.storefront_rounded,
                  title: 'No restaurants found',
                  subtitle: 'Create a store to manage menu items',
                )
              : Column(
                  children: [
                    if (_restaurants.length > 1)
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          scrollDirection: Axis.horizontal,
                          itemCount: _restaurants.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final restaurant = _restaurants[index];
                            final selected = _selectedRestaurant?.id == restaurant.id;
                            return ChoiceChip(
                              label: Text(restaurant.name),
                              selected: selected,
                              onSelected: (_) => _changeRestaurant(restaurant),
                            );
                          },
                        ),
                      ),
                    Expanded(
                      child: _menuItems.isEmpty
                          ? _buildEmptyState(
                              icon: Icons.fastfood_rounded,
                              title: 'No menu items yet',
                              subtitle: 'Add your first item to this store',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _menuItems.length,
                              itemBuilder: (context, index) {
                                final item = _menuItems[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: AppCard(
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceVariant,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Icon(Icons.fastfood_rounded, color: AppColors.textSecondary, size: 28),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.name,
                                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: item.isAvailable
                                                          ? AppColors.success.withValues(alpha: 0.1)
                                                          : AppColors.error.withValues(alpha: 0.1),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: Text(
                                                      item.isAvailable ? 'Available' : 'Unavailable',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color: item.isAvailable ? AppColors.success : AppColors.error,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(Icons.attach_money_rounded, size: 14, color: AppColors.textSecondary),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    Formatters.formatCurrency(item.price),
                                                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton(
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.edit_rounded, size: 18),
                                                  SizedBox(width: 8),
                                                  Text('Edit'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'toggle',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.toggle_on_rounded, size: 18),
                                                  SizedBox(width: 8),
                                                  Text('Toggle Availability'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                                                  SizedBox(width: 8),
                                                  Text('Delete', style: TextStyle(color: AppColors.error)),
                                                ],
                                              ),
                                            ),
                                          ],
                                          onSelected: (value) {
                                            if (value == 'toggle') {
                                              getIt<VendorRepository>().toggleMenuItemAvailability(item.id).then((_) => _loadMenuItems());
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 48, color: AppColors.textHint),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
