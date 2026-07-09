import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/cart.dart';
import '../../../domain/entities/menu_item.dart';
import '../../../domain/repositories/cart_repository.dart';

// Events
abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class LoadCart extends CartEvent {
  final String userId;

  const LoadCart({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AddToCart extends CartEvent {
  final String userId;
  final MenuItem menuItem;
  final int quantity;
  final List<String> customizations;

  const AddToCart({
    required this.userId,
    required this.menuItem,
    required this.quantity,
    this.customizations = const [],
  });

  @override
  List<Object?> get props => [userId, menuItem, quantity, customizations];
}

class UpdateCartItemQuantity extends CartEvent {
  final String cartItemId;
  final int quantity;

  const UpdateCartItemQuantity({
    required this.cartItemId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [cartItemId, quantity];
}

class RemoveFromCart extends CartEvent {
  final String cartItemId;

  const RemoveFromCart({required this.cartItemId});

  @override
  List<Object?> get props => [cartItemId];
}

class ClearCart extends CartEvent {
  final String userId;

  const ClearCart({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class ApplyPromoCode extends CartEvent {
  final String userId;
  final String promoCode;

  const ApplyPromoCode({
    required this.userId,
    required this.promoCode,
  });

  @override
  List<Object?> get props => [userId, promoCode];
}

// States
abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final Cart cart;

  const CartLoaded({required this.cart});

  @override
  List<Object?> get props => [cart];
}

class CartError extends CartState {
  final String message;

  const CartError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CartItemAdded extends CartState {
  final Cart cart;
  final String itemName;

  const CartItemAdded({required this.cart, required this.itemName});

  @override
  List<Object?> get props => [cart, itemName];
}

// BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _cartRepository;
  String? _currentUserId;

  CartBloc(this._cartRepository) : super(CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddToCart>(_onAddToCart);
    on<UpdateCartItemQuantity>(_onUpdateCartItemQuantity);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<ClearCart>(_onClearCart);
    on<ApplyPromoCode>(_onApplyPromoCode);
  }

  Future<void> _onLoadCart(
    LoadCart event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    _currentUserId = event.userId;
    try {
      final cart = await _cartRepository.getCart(event.userId);
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onAddToCart(
    AddToCart event,
    Emitter<CartState> emit,
  ) async {
    _currentUserId = event.userId;
    try {
      final cart = await _cartRepository.addToCart(
        event.userId,
        event.menuItem,
        event.quantity,
        event.customizations,
      );
      emit(CartItemAdded(cart: cart, itemName: event.menuItem.name));
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onUpdateCartItemQuantity(
    UpdateCartItemQuantity event,
    Emitter<CartState> emit,
  ) async {
    if (_currentUserId == null) return;
    try {
      final cart = await _cartRepository.updateCartItemQuantity(
        event.cartItemId,
        event.quantity,
      );
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCart event,
    Emitter<CartState> emit,
  ) async {
    if (_currentUserId == null) return;
    try {
      final cart = await _cartRepository.removeFromCart(event.cartItemId);
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onClearCart(
    ClearCart event,
    Emitter<CartState> emit,
  ) async {
    _currentUserId = event.userId;
    try {
      final cart = await _cartRepository.clearCart(event.userId);
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString()));
    }
  }

  Future<void> _onApplyPromoCode(
    ApplyPromoCode event,
    Emitter<CartState> emit,
  ) async {
    _currentUserId = event.userId;
    try {
      final cart = await _cartRepository.applyPromoCode(
        event.userId,
        event.promoCode,
      );
      emit(CartLoaded(cart: cart));
    } catch (e) {
      emit(CartError(message: e.toString().replaceAll('Exception: ', '')));
    }
  }
}
