import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/restaurant.dart';
import '../../../domain/entities/menu_item.dart';
import '../../../domain/repositories/restaurant_repository.dart';

// Events
abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();

  @override
  List<Object?> get props => [];
}

class LoadRestaurants extends RestaurantEvent {}

class SearchRestaurants extends RestaurantEvent {
  final String query;

  const SearchRestaurants({required this.query});

  @override
  List<Object?> get props => [query];
}

class FilterByCategory extends RestaurantEvent {
  final String category;

  const FilterByCategory({required this.category});

  @override
  List<Object?> get props => [category];
}

class LoadMenuItems extends RestaurantEvent {
  final String restaurantId;

  const LoadMenuItems({required this.restaurantId});

  @override
  List<Object?> get props => [restaurantId];
}

class LoadCategories extends RestaurantEvent {}

class SelectRestaurant extends RestaurantEvent {
  final Restaurant restaurant;

  const SelectRestaurant({required this.restaurant});

  @override
  List<Object?> get props => [restaurant];
}

// States
abstract class RestaurantState extends Equatable {
  const RestaurantState();

  @override
  List<Object?> get props => [];
}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantsLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  final List<String> categories;
  final String selectedCategory;
  final Restaurant? selectedRestaurant;
  final List<MenuItem> menuItems;

  const RestaurantsLoaded({
    required this.restaurants,
    required this.categories,
    this.selectedCategory = 'All',
    this.selectedRestaurant,
    this.menuItems = const [],
  });

  RestaurantsLoaded copyWith({
    List<Restaurant>? restaurants,
    List<String>? categories,
    String? selectedCategory,
    Restaurant? selectedRestaurant,
    List<MenuItem>? menuItems,
  }) {
    return RestaurantsLoaded(
      restaurants: restaurants ?? this.restaurants,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedRestaurant: selectedRestaurant ?? this.selectedRestaurant,
      menuItems: menuItems ?? this.menuItems,
    );
  }

  @override
  List<Object?> get props => [restaurants, categories, selectedCategory, selectedRestaurant, menuItems];
}

class RestaurantError extends RestaurantState {
  final String message;

  const RestaurantError({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository _restaurantRepository;

  RestaurantBloc(this._restaurantRepository) : super(RestaurantInitial()) {
    on<LoadRestaurants>(_onLoadRestaurants);
    on<SearchRestaurants>(_onSearchRestaurants);
    on<FilterByCategory>(_onFilterByCategory);
    on<LoadMenuItems>(_onLoadMenuItems);
    on<LoadCategories>(_onLoadCategories);
    on<SelectRestaurant>(_onSelectRestaurant);
  }

  Future<void> _onLoadRestaurants(
    LoadRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(RestaurantLoading());
    try {
      final restaurants = await _restaurantRepository.getRestaurants();
      final categories = await _restaurantRepository.getCategories();
      emit(RestaurantsLoaded(
        restaurants: restaurants,
        categories: categories,
      ));
    } catch (e) {
      emit(RestaurantError(message: e.toString()));
    }
  }

  Future<void> _onSearchRestaurants(
    SearchRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;
    if (currentState is RestaurantsLoaded) {
      emit(RestaurantLoading());
      try {
        final restaurants = await _restaurantRepository.searchRestaurants(event.query);
        emit(currentState.copyWith(
          restaurants: restaurants,
          selectedCategory: 'All',
        ));
      } catch (e) {
        emit(RestaurantError(message: e.toString()));
      }
    }
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;
    if (currentState is RestaurantsLoaded) {
      emit(RestaurantLoading());
      try {
        final restaurants = await _restaurantRepository.getRestaurantsByCategory(event.category);
        emit(currentState.copyWith(
          restaurants: restaurants,
          selectedCategory: event.category,
        ));
      } catch (e) {
        emit(RestaurantError(message: e.toString()));
      }
    }
  }

  Future<void> _onLoadMenuItems(
    LoadMenuItems event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;
    if (currentState is RestaurantsLoaded) {
      try {
        final menuItems = await _restaurantRepository.getMenuItems(event.restaurantId);
        emit(currentState.copyWith(menuItems: menuItems));
      } catch (e) {
        emit(RestaurantError(message: e.toString()));
      }
    }
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;
    if (currentState is RestaurantsLoaded) {
      try {
        final categories = await _restaurantRepository.getCategories();
        emit(currentState.copyWith(categories: categories));
      } catch (e) {
        emit(RestaurantError(message: e.toString()));
      }
    }
  }

  Future<void> _onSelectRestaurant(
    SelectRestaurant event,
    Emitter<RestaurantState> emit,
  ) async {
    final currentState = state;
    if (currentState is RestaurantsLoaded) {
      try {
        final menuItems = await _restaurantRepository.getMenuItems(event.restaurant.id);
        emit(currentState.copyWith(
          selectedRestaurant: event.restaurant,
          menuItems: menuItems,
        ));
      } catch (e) {
        emit(RestaurantError(message: e.toString()));
      }
    }
  }
}
