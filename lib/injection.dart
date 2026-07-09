import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide LocalStorage;
import 'data/datasources/local/local_storage.dart';
import 'data/datasources/local/database_helper.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/restaurant_repository_impl.dart';
import 'data/repositories/order_repository_impl.dart';
import 'data/repositories/cart_repository_impl.dart';
import 'data/repositories/support_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/vendor_repository_impl.dart';
import 'data/repositories/review_repository_impl.dart';
import 'data/repositories/notification_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/restaurant_repository.dart';
import 'domain/repositories/order_repository.dart';
import 'domain/repositories/cart_repository.dart';
import 'domain/repositories/support_repository.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/repositories/vendor_repository.dart';
import 'domain/repositories/review_repository.dart';
import 'domain/repositories/notification_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/restaurant/restaurant_bloc.dart';
import 'presentation/blocs/cart/cart_bloc.dart';
import 'presentation/blocs/order/order_bloc.dart';
import 'presentation/blocs/user/user_bloc.dart';
import 'presentation/blocs/vendor/vendor_bloc.dart';
import 'presentation/blocs/notification/notification_bloc.dart';
import 'presentation/blocs/support/support_bloc.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  // Data Sources
  final localStorage = await LocalStorage.init();
  getIt.registerSingleton<LocalStorage>(localStorage);

  getIt.registerSingleton<DatabaseHelper>(DatabaseHelper.instance);

  // Supabase Client
  getIt.registerSingleton<SupabaseClient>(Supabase.instance.client);

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<LocalStorage>(), getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<RestaurantRepository>(
    () => RestaurantRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(),
  );

  getIt.registerLazySingleton<SupportRepository>(
    () => SupportRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<VendorRepository>(
    () => VendorRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(getIt<SupabaseClient>()),
  );

  // BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(getIt<AuthRepository>()),
  );

  getIt.registerFactory<RestaurantBloc>(
    () => RestaurantBloc(getIt<RestaurantRepository>()),
  );

  getIt.registerFactory<CartBloc>(
    () => CartBloc(getIt<CartRepository>()),
  );

  getIt.registerFactory<OrderBloc>(
    () => OrderBloc(
      getIt<OrderRepository>(),
      getIt<CartRepository>(),
      getIt<NotificationRepository>(),
    ),
  );

  getIt.registerFactory<UserBloc>(
    () => UserBloc(getIt<UserRepository>()),
  );

  getIt.registerFactory<VendorBloc>(
    () => VendorBloc(
      getIt<VendorRepository>(),
      getIt<OrderRepository>(),
    ),
  );

  getIt.registerFactory<NotificationBloc>(
    () => NotificationBloc(getIt<NotificationRepository>()),
  );

  getIt.registerFactory<SupportBloc>(
    () => SupportBloc(getIt<SupportRepository>()),
  );
}
