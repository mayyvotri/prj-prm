import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'domain/entities/user.dart';
import 'injection.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/restaurant/restaurant_bloc.dart';
import 'presentation/blocs/cart/cart_bloc.dart';
import 'presentation/blocs/order/order_bloc.dart';
import 'presentation/blocs/notification/notification_bloc.dart';
import 'presentation/blocs/user/user_bloc.dart';
import 'presentation/blocs/vendor/vendor_bloc.dart';

class FoodHubApp extends StatelessWidget {
  const FoodHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider<RestaurantBloc>(
          create: (context) => getIt<RestaurantBloc>()..add(LoadRestaurants()),
        ),
        BlocProvider<CartBloc>(
          create: (context) => getIt<CartBloc>(),
        ),
        BlocProvider<OrderBloc>(
          create: (context) => getIt<OrderBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (context) => getIt<NotificationBloc>()..add(LoadNotifications()),
        ),
        BlocProvider<UserBloc>(
          create: (context) => getIt<UserBloc>(),
        ),
        BlocProvider<VendorBloc>(
          create: (context) => getIt<VendorBloc>(),
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          User? currentUser;
          UserRole? role;

          if (state is AuthAuthenticated) {
            currentUser = state.user;
            role = state.user.role;
          }

          return MaterialApp.router(
            title: 'FoodHub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.router(currentUser, role),
          );
        },
      ),
    );
  }
}
