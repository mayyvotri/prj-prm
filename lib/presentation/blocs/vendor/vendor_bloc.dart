import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/vendor.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/repositories/vendor_repository.dart';
import '../../../domain/repositories/order_repository.dart';

// Events
abstract class VendorEvent extends Equatable {
  const VendorEvent();

  @override
  List<Object?> get props => [];
}

class LoadVendorProfile extends VendorEvent {
  final String userId;

  const LoadVendorProfile({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadVendorOrders extends VendorEvent {
  final String vendorId;

  const LoadVendorOrders({required this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

class UpdateVendorProfile extends VendorEvent {
  final Vendor vendor;

  const UpdateVendorProfile({required this.vendor});

  @override
  List<Object?> get props => [vendor];
}

class ApproveVendorOrder extends VendorEvent {
  final String orderId;

  const ApproveVendorOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class RejectVendorOrder extends VendorEvent {
  final String orderId;

  const RejectVendorOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}

class LoadAllVendors extends VendorEvent {}

class ApproveVendor extends VendorEvent {
  final String vendorId;

  const ApproveVendor({required this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

class RejectVendor extends VendorEvent {
  final String vendorId;

  const RejectVendor({required this.vendorId});

  @override
  List<Object?> get props => [vendorId];
}

// States
abstract class VendorState extends Equatable {
  const VendorState();

  @override
  List<Object?> get props => [];
}

class VendorInitial extends VendorState {}

class VendorLoading extends VendorState {}

class VendorProfileLoaded extends VendorState {
  final Vendor vendor;
  final List<Order> orders;

  const VendorProfileLoaded({
    required this.vendor,
    this.orders = const [],
  });

  @override
  List<Object?> get props => [vendor, orders];
}

class VendorOrdersLoaded extends VendorState {
  final List<Order> orders;

  const VendorOrdersLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class VendorsLoaded extends VendorState {
  final List<Vendor> vendors;
  final List<Vendor> pendingVendors;

  const VendorsLoaded({
    required this.vendors,
    this.pendingVendors = const [],
  });

  @override
  List<Object?> get props => [vendors, pendingVendors];
}

class VendorError extends VendorState {
  final String message;

  const VendorError({required this.message});

  @override
  List<Object?> get props => [message];
}

class VendorActionSuccess extends VendorState {
  final String message;

  const VendorActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class VendorBloc extends Bloc<VendorEvent, VendorState> {
  final VendorRepository _vendorRepository;
  final OrderRepository _orderRepository;

  VendorBloc(this._vendorRepository, this._orderRepository) : super(VendorInitial()) {
    on<LoadVendorProfile>(_onLoadVendorProfile);
    on<LoadVendorOrders>(_onLoadVendorOrders);
    on<UpdateVendorProfile>(_onUpdateVendorProfile);
    on<ApproveVendorOrder>(_onApproveVendorOrder);
    on<RejectVendorOrder>(_onRejectVendorOrder);
    on<LoadAllVendors>(_onLoadAllVendors);
    on<ApproveVendor>(_onApproveVendor);
    on<RejectVendor>(_onRejectVendor);
  }

  Future<void> _onLoadVendorProfile(
    LoadVendorProfile event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      final vendor = await _vendorRepository.getVendorByUserId(event.userId);
      if (vendor != null) {
        final orders = await _orderRepository.getVendorOrders(vendor.id);
        emit(VendorProfileLoaded(vendor: vendor, orders: orders));
      } else {
        emit(const VendorError(message: 'Vendor profile not found'));
      }
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onLoadVendorOrders(
    LoadVendorOrders event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      final orders = await _orderRepository.getVendorOrders(event.vendorId);
      emit(VendorOrdersLoaded(orders: orders));
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onUpdateVendorProfile(
    UpdateVendorProfile event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      await _vendorRepository.updateVendor(event.vendor);
      emit(VendorActionSuccess(message: 'Profile updated successfully'));
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onApproveVendorOrder(
    ApproveVendorOrder event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      await _orderRepository.updateOrderStatus(event.orderId, OrderStatus.confirmed);
      emit(const VendorActionSuccess(message: 'Order approved'));
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onRejectVendorOrder(
    RejectVendorOrder event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      await _orderRepository.updateOrderStatus(event.orderId, OrderStatus.cancelled);
      emit(const VendorActionSuccess(message: 'Order rejected'));
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onLoadAllVendors(
    LoadAllVendors event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      final vendors = await _vendorRepository.getAllVendors();
      final pendingVendors = await _vendorRepository.getPendingVendors();
      emit(VendorsLoaded(vendors: vendors, pendingVendors: pendingVendors));
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onApproveVendor(
    ApproveVendor event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      await _vendorRepository.approveVendor(event.vendorId);
      emit(const VendorActionSuccess(message: 'Vendor approved'));
      add(LoadAllVendors());
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }

  Future<void> _onRejectVendor(
    RejectVendor event,
    Emitter<VendorState> emit,
  ) async {
    emit(VendorLoading());
    try {
      await _vendorRepository.rejectVendor(event.vendorId);
      emit(const VendorActionSuccess(message: 'Vendor rejected'));
      add(LoadAllVendors());
    } catch (e) {
      emit(VendorError(message: e.toString()));
    }
  }
}
