import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/entities/cart.dart';
import '../../../domain/entities/notification.dart';
import '../../../domain/repositories/order_repository.dart';
import '../../../domain/repositories/cart_repository.dart';
import '../../../domain/repositories/notification_repository.dart';

// Events
abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class CreateOrder extends OrderEvent {
  final String userId;
  final String vendorId;
  final String restaurantId;
  final String restaurantName;
  final Cart cart;
  final DateTime pickupDate;
  final DateTime pickupTime;
  final String paymentMethod;
  final String? specialInstructions;

  const CreateOrder({
    required this.userId,
    required this.vendorId,
    required this.restaurantId,
    required this.restaurantName,
    required this.cart,
    required this.pickupDate,
    required this.pickupTime,
    required this.paymentMethod,
    this.specialInstructions,
  });

  @override
  List<Object?> get props => [
        userId,
        vendorId,
        restaurantId,
        restaurantName,
        cart,
        pickupDate,
        pickupTime,
        paymentMethod,
        specialInstructions,
      ];
}

class LoadUserOrders extends OrderEvent {
  final String userId;

  const LoadUserOrders({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadVendorOrders extends OrderEvent {
  final String vendorId;

  const LoadVendorOrders({required this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

class LoadAllOrders extends OrderEvent {}

class UpdateOrderStatus extends OrderEvent {
  final String orderId;
  final OrderStatus status;

  const UpdateOrderStatus({
    required this.orderId,
    required this.status,
  });

  @override
  List<Object?> get props => [orderId, status];
}

class CancelOrder extends OrderEvent {
  final String orderId;

  const CancelOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class VerifyPickup extends OrderEvent {
  final String orderId;
  final String otpCode;

  const VerifyPickup({
    required this.orderId,
    required this.otpCode,
  });

  @override
  List<Object?> get props => [orderId, otpCode];
}

class LoadOrderDetails extends OrderEvent {
  final String orderId;

  const LoadOrderDetails({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

// States
abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderCreated extends OrderState {
  final Order order;

  const OrderCreated({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrdersLoaded extends OrderState {
  final List<Order> orders;

  const OrdersLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class OrderDetailsLoaded extends OrderState {
  final Order order;

  const OrderDetailsLoaded({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrderStatusUpdated extends OrderState {
  final Order order;

  const OrderStatusUpdated({required this.order});

  @override
  List<Object?> get props => [order];
}

class PickupVerified extends OrderState {
  final Order order;

  const PickupVerified({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrderError extends OrderState {
  final String message;

  const OrderError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PickupVerificationFailed extends OrderState {
  final String message;

  const PickupVerificationFailed({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;
  final CartRepository _cartRepository;
  final NotificationRepository _notificationRepository;

  OrderBloc(
    this._orderRepository,
    this._cartRepository,
    this._notificationRepository,
  ) : super(OrderInitial()) {
    on<CreateOrder>(_onCreateOrder);
    on<LoadUserOrders>(_onLoadUserOrders);
    on<LoadVendorOrders>(_onLoadVendorOrders);
    on<LoadAllOrders>(_onLoadAllOrders);
    on<UpdateOrderStatus>(_onUpdateOrderStatus);
    on<CancelOrder>(_onCancelOrder);
    on<VerifyPickup>(_onVerifyPickup);
    on<LoadOrderDetails>(_onLoadOrderDetails);
  }

  Future<void> _onCreateOrder(
    CreateOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final order = await _orderRepository.createOrder(
        userId: event.userId,
        vendorId: event.vendorId,
        restaurantId: event.restaurantId,
        restaurantName: event.restaurantName,
        items: event.cart.items,
        pickupDate: event.pickupDate,
        pickupTime: event.pickupTime,
        paymentMethod: event.paymentMethod,
        specialInstructions: event.specialInstructions,
      );

      // Clear cart after successful order
      await _cartRepository.clearCart(event.userId);

      // Create notification for vendor (non-blocking)
      _createNotificationSafely(
        userId: event.vendorId,
        title: 'New Order',
        message: 'You have a new order #${order.id.substring(0, 8)}',
        type: NotificationType.orderStatus,
        orderId: order.id,
      );

      emit(OrderCreated(order: order));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _createNotificationSafely({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? orderId,
  }) async {
    try {
      await _notificationRepository.createNotification(
        userId: userId,
        title: title,
        message: message,
        type: type,
        orderId: orderId,
      );
    } catch (e) {
      // Silently fail notification - don't affect main flow
      debugPrint('Failed to create notification: $e');
    }
  }

  Future<void> _onLoadUserOrders(
    LoadUserOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final orders = await _orderRepository.getUserOrders(event.userId);
      emit(OrdersLoaded(orders: orders));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadVendorOrders(
    LoadVendorOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final orders = await _orderRepository.getVendorOrders(event.vendorId);
      emit(OrdersLoaded(orders: orders));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadAllOrders(
    LoadAllOrders event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final orders = await _orderRepository.getAllOrders();
      emit(OrdersLoaded(orders: orders));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatus event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final order = await _orderRepository.updateOrderStatus(
        event.orderId,
        event.status,
      );

      // Create notification for user (non-blocking)
      if (order.userId != null) {
        _createNotificationSafely(
          userId: order.userId!,
          title: 'Order Status Update',
          message: 'Your order #${order.id.substring(0, 8)} is now ${order.statusText}',
          type: NotificationType.orderStatus,
          orderId: order.id,
        );
      }

      emit(OrderStatusUpdated(order: order));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onCancelOrder(
    CancelOrder event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final order = await _orderRepository.cancelOrder(event.orderId);
      emit(OrderStatusUpdated(order: order));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onVerifyPickup(
    VerifyPickup event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final isValid = await _orderRepository.verifyPickup(
        event.orderId,
        event.otpCode,
      );

      if (isValid) {
        final order = await _orderRepository.updateOrderStatus(
          event.orderId,
          OrderStatus.pickedUp,
        );
        emit(PickupVerified(order: order));
      } else {
        emit(const PickupVerificationFailed(message: 'Invalid OTP code'));
      }
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadOrderDetails(
    LoadOrderDetails event,
    Emitter<OrderState> emit,
  ) async {
    emit(OrderLoading());
    try {
      final order = await _orderRepository.getOrderById(event.orderId);
      if (order != null) {
        emit(OrderDetailsLoaded(order: order));
      } else {
        emit(const OrderError(message: 'Order not found'));
      }
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }
}
