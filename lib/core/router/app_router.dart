import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/user.dart';
import '../../core/constants/app_colors.dart';
import '../../presentation/screens/auth/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/customer/home/home_screen.dart';
import '../../presentation/screens/customer/restaurant/restaurant_detail_screen.dart';
import '../../presentation/screens/customer/restaurant/menu_item_detail_screen.dart';
import '../../presentation/screens/customer/cart/cart_screen.dart';
import '../../presentation/screens/customer/cart/pickup_slot_screen.dart';
import '../../presentation/screens/customer/checkout/checkout_screen.dart';
import '../../presentation/screens/customer/checkout/payment_screen.dart';
import '../../presentation/screens/customer/checkout/order_confirmation_screen.dart';
import '../../presentation/screens/customer/orders/order_history_screen.dart';
import '../../presentation/screens/customer/orders/order_detail_screen.dart';
import '../../presentation/screens/customer/orders/order_tracking_screen.dart';
import '../../presentation/screens/customer/orders/rating_screen.dart';
import '../../presentation/screens/customer/profile/profile_screen.dart';
import '../../presentation/screens/customer/profile/edit_profile_screen.dart';
import '../../presentation/screens/customer/profile/support_screen.dart';
import '../../presentation/screens/customer/profile/notifications_screen.dart';
import '../../presentation/screens/vendor/dashboard/vendor_dashboard_screen.dart';
import '../../presentation/screens/vendor/orders/vendor_orders_screen.dart';
import '../../presentation/screens/vendor/orders/vendor_order_detail_screen.dart';
import '../../presentation/screens/vendor/orders/pickup_verification_screen.dart';
import '../../presentation/screens/vendor/menu/vendor_menu_screen.dart';
import '../../presentation/screens/vendor/menu/add_edit_menu_item_screen.dart';
import '../../presentation/screens/vendor/settings/vendor_settings_screen.dart';
import '../../presentation/screens/admin/dashboard/admin_dashboard_screen.dart';
import '../../presentation/screens/admin/users/admin_users_screen.dart';
import '../../presentation/screens/admin/vendors/admin_vendors_screen.dart';
import '../../presentation/screens/admin/orders/admin_orders_screen.dart';
import '../../presentation/screens/admin/settings/admin_settings_screen.dart';
import '../../presentation/widgets/common/main_scaffold.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(User? currentUser, UserRole? role) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const SplashScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/login',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const LoginScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/register',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const RegisterScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/forgot-password',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const ForgotPasswordScreen(),
            transitionColor: AppColors.primary,
          ),
        ),

        // Customer Routes
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainScaffold(role: UserRole.customer, child: child),
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const HomeScreen(),
                transitionColor: AppColors.accent,
              ),
            ),
            GoRoute(
              path: '/cart',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const CartScreen(),
                transitionColor: AppColors.accent,
              ),
            ),
            GoRoute(
              path: '/orders',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const OrderHistoryScreen(),
                transitionColor: AppColors.accent,
              ),
            ),
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const ProfileScreen(),
                transitionColor: AppColors.accent,
              ),
            ),
          ],
        ),

        // Restaurant Detail (outside shell for custom navigation)
        GoRoute(
          path: '/restaurant/:id',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            RestaurantDetailScreen(
              restaurantId: state.pathParameters['id']!,
            ),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/menu-item/:id',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            MenuItemDetailScreen(
              menuItemId: state.pathParameters['id']!,
            ),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/pickup-slot',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const PickupSlotScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/checkout',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const CheckoutScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/payment',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const PaymentScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/order-confirmation/:orderId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            OrderConfirmationScreen(
              orderId: state.pathParameters['orderId']!,
            ),
            transitionColor: AppColors.success,
          ),
        ),
        GoRoute(
          path: '/order-tracking/:orderId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            OrderTrackingScreen(
              orderId: state.pathParameters['orderId']!,
            ),
            transitionColor: AppColors.info,
          ),
        ),
        GoRoute(
          path: '/order-detail/:orderId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            OrderDetailScreen(
              orderId: state.pathParameters['orderId']!,
            ),
            transitionColor: AppColors.info,
          ),
        ),
        GoRoute(
          path: '/rating/:orderId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            RatingScreen(
              orderId: state.pathParameters['orderId']!,
            ),
            transitionColor: AppColors.warning,
          ),
        ),
        GoRoute(
          path: '/edit-profile',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const EditProfileScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/support',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const SupportScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/notifications',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const NotificationsScreen(),
            transitionColor: AppColors.primary,
          ),
        ),

        // Vendor Routes
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainScaffold(role: UserRole.vendor, child: child),
          routes: [
            GoRoute(
              path: '/vendor/dashboard',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const VendorDashboardScreen(),
                transitionColor: AppColors.primary,
              ),
            ),
            GoRoute(
              path: '/vendor/orders',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const VendorOrdersScreen(),
                transitionColor: AppColors.primary,
              ),
            ),
            GoRoute(
              path: '/vendor/menu',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const VendorMenuScreen(),
                transitionColor: AppColors.primary,
              ),
            ),
            GoRoute(
              path: '/vendor/settings',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const VendorSettingsScreen(),
                transitionColor: AppColors.primary,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/vendor/order-detail/:orderId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            VendorOrderDetailScreen(
              orderId: state.pathParameters['orderId']!,
            ),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/vendor/pickup-verification',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const PickupVerificationScreen(),
            transitionColor: AppColors.success,
          ),
        ),
        GoRoute(
          path: '/vendor/add-menu-item',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            const AddEditMenuItemScreen(),
            transitionColor: AppColors.primary,
          ),
        ),
        GoRoute(
          path: '/vendor/edit-menu-item/:itemId',
          pageBuilder: (context, state) => _buildPageWithTransition(
            state,
            AddEditMenuItemScreen(
              menuItemId: state.pathParameters['itemId'],
            ),
            transitionColor: AppColors.primary,
          ),
        ),

        // Admin Routes
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainScaffold(role: UserRole.admin, child: child),
          routes: [
            GoRoute(
              path: '/admin/dashboard',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const AdminDashboardScreen(),
                transitionColor: AppColors.secondary,
              ),
            ),
            GoRoute(
              path: '/admin/users',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const AdminUsersScreen(),
                transitionColor: AppColors.secondary,
              ),
            ),
            GoRoute(
              path: '/admin/vendors',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const AdminVendorsScreen(),
                transitionColor: AppColors.secondary,
              ),
            ),
            GoRoute(
              path: '/admin/orders',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const AdminOrdersScreen(),
                transitionColor: AppColors.secondary,
              ),
            ),
            GoRoute(
              path: '/admin/settings',
              pageBuilder: (context, state) => _buildPageWithTransition(
                state,
                const AdminSettingsScreen(),
                transitionColor: AppColors.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Page<T> _buildPageWithTransition<T>(
    GoRouterState state,
    Widget child, {
    Color? transitionColor,
  }) {
    final color = transitionColor ?? AppColors.primary;

    return MaterialPage<T>(
      key: state.pageKey,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: color, end: color),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return ColoredBox(
              color: value ?? AppColors.background,
              child: child,
            );
          },
          child: child,
        ),
      ),
    );
  }
}
