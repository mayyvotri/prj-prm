import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/support_ticket.dart';
import '../../../domain/repositories/support_repository.dart';

// Events
abstract class SupportEvent extends Equatable {
  const SupportEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserTickets extends SupportEvent {
  final String userId;

  const LoadUserTickets({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CreateSupportTicket extends SupportEvent {
  final String userId;
  final String userName;
  final String? orderId;
  final IssueType issueType;
  final String subject;
  final String description;
  final String? attachmentUrl;

  const CreateSupportTicket({
    required this.userId,
    required this.userName,
    this.orderId,
    required this.issueType,
    required this.subject,
    required this.description,
    this.attachmentUrl,
  });

  @override
  List<Object?> get props => [userId, userName, orderId, issueType, subject, description, attachmentUrl];
}

class LoadAllTickets extends SupportEvent {}

class UpdateTicketStatus extends SupportEvent {
  final String ticketId;
  final TicketStatus status;

  const UpdateTicketStatus({
    required this.ticketId,
    required this.status,
  });

  @override
  List<Object?> get props => [ticketId, status];
}

class AddAdminResponse extends SupportEvent {
  final String ticketId;
  final String response;

  const AddAdminResponse({
    required this.ticketId,
    required this.response,
  });

  @override
  List<Object?> get props => [ticketId, response];
}

// States
abstract class SupportState extends Equatable {
  const SupportState();

  @override
  List<Object?> get props => [];
}

class SupportInitial extends SupportState {}

class SupportLoading extends SupportState {}

class SupportTicketsLoaded extends SupportState {
  final List<SupportTicket> tickets;

  const SupportTicketsLoaded({required this.tickets});

  @override
  List<Object?> get props => [tickets];
}

class SupportTicketCreated extends SupportState {
  final SupportTicket ticket;

  const SupportTicketCreated({required this.ticket});

  @override
  List<Object?> get props => [ticket];
}

class SupportError extends SupportState {
  final String message;

  const SupportError({required this.message});

  @override
  List<Object?> get props => [message];
}

class SupportActionSuccess extends SupportState {
  final String message;

  const SupportActionSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class SupportBloc extends Bloc<SupportEvent, SupportState> {
  final SupportRepository _supportRepository;

  SupportBloc(this._supportRepository) : super(SupportInitial()) {
    on<LoadUserTickets>(_onLoadUserTickets);
    on<CreateSupportTicket>(_onCreateTicket);
    on<LoadAllTickets>(_onLoadAllTickets);
    on<UpdateTicketStatus>(_onUpdateTicketStatus);
    on<AddAdminResponse>(_onAddAdminResponse);
  }

  Future<void> _onLoadUserTickets(
    LoadUserTickets event,
    Emitter<SupportState> emit,
  ) async {
    emit(SupportLoading());
    try {
      final tickets = await _supportRepository.getUserTickets(event.userId);
      emit(SupportTicketsLoaded(tickets: tickets));
    } catch (e) {
      emit(SupportError(message: e.toString()));
    }
  }

  Future<void> _onCreateTicket(
    CreateSupportTicket event,
    Emitter<SupportState> emit,
  ) async {
    emit(SupportLoading());
    try {
      final ticket = await _supportRepository.createTicket(
        userId: event.userId,
        userName: event.userName,
        orderId: event.orderId,
        issueType: event.issueType,
        subject: event.subject,
        description: event.description,
        attachmentUrl: event.attachmentUrl,
      );
      emit(SupportTicketCreated(ticket: ticket));
    } catch (e) {
      emit(SupportError(message: e.toString()));
    }
  }

  Future<void> _onLoadAllTickets(
    LoadAllTickets event,
    Emitter<SupportState> emit,
  ) async {
    emit(SupportLoading());
    try {
      final tickets = await _supportRepository.getAllTickets();
      emit(SupportTicketsLoaded(tickets: tickets));
    } catch (e) {
      emit(SupportError(message: e.toString()));
    }
  }

  Future<void> _onUpdateTicketStatus(
    UpdateTicketStatus event,
    Emitter<SupportState> emit,
  ) async {
    emit(SupportLoading());
    try {
      await _supportRepository.updateTicketStatus(event.ticketId, event.status);
      emit(const SupportActionSuccess(message: 'Ticket status updated'));
      add(LoadAllTickets());
    } catch (e) {
      emit(SupportError(message: e.toString()));
    }
  }

  Future<void> _onAddAdminResponse(
    AddAdminResponse event,
    Emitter<SupportState> emit,
  ) async {
    emit(SupportLoading());
    try {
      await _supportRepository.addAdminResponse(event.ticketId, event.response);
      emit(const SupportActionSuccess(message: 'Response added'));
      add(LoadAllTickets());
    } catch (e) {
      emit(SupportError(message: e.toString()));
    }
  }
}
