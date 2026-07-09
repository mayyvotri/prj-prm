import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/user_repository.dart';

// Events
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUsers extends UserEvent {}

class SearchUsers extends UserEvent {
  final String query;

  const SearchUsers({required this.query});

  @override
  List<Object?> get props => [query];
}

class SuspendUser extends UserEvent {
  final String userId;

  const SuspendUser({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class ActivateUser extends UserEvent {
  final String userId;

  const ActivateUser({required this.userId});

  @override
  List<Object?> get props => [userId];
}

// States
abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UsersLoaded extends UserState {
  final List<User> users;

  const UsersLoaded({required this.users});

  @override
  List<Object?> get props => [users];
}

class UserError extends UserState {
  final String message;

  const UserError({required this.message});

  @override
  List<Object?> get props => [message];
}

class UserActionSuccess extends UserState {
  final String message;

  const UserActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _userRepository;

  UserBloc(this._userRepository) : super(UserInitial()) {
    on<LoadUsers>(_onLoadUsers);
    on<SearchUsers>(_onSearchUsers);
    on<SuspendUser>(_onSuspendUser);
    on<ActivateUser>(_onActivateUser);
  }

  Future<void> _onLoadUsers(
    LoadUsers event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final users = await _userRepository.getAllUsers();
      emit(UsersLoaded(users: users));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onSearchUsers(
    SearchUsers event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final users = await _userRepository.searchUsers(event.query);
      emit(UsersLoaded(users: users));
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onSuspendUser(
    SuspendUser event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      await _userRepository.suspendUser(event.userId);
      emit(const UserActionSuccess(message: 'User suspended successfully'));
      add(LoadUsers());
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }

  Future<void> _onActivateUser(
    ActivateUser event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      await _userRepository.activateUser(event.userId);
      emit(const UserActionSuccess(message: 'User activated successfully'));
      add(LoadUsers());
    } catch (e) {
      emit(UserError(message: e.toString()));
    }
  }
}
