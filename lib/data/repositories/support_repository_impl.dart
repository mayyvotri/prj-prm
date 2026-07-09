import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';
import '../models/support_ticket_model.dart';

class SupportRepositoryImpl implements SupportRepository {
  final SupabaseClient _supabaseClient;
  final _uuid = const Uuid();

  SupportRepositoryImpl(this._supabaseClient);

  @override
  Future<List<SupportTicket>> getUserTickets(String userId) async {
    final response = await _supabaseClient
        .from('support_tickets')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return response.map((json) => _ticketFromJson(json)).toList();
  }

  @override
  Future<SupportTicket?> getTicketById(String ticketId) async {
    final response = await _supabaseClient
        .from('support_tickets')
        .select()
        .eq('id', ticketId)
        .maybeSingle();
    
    if (response == null) return null;
    return _ticketFromJson(response);
  }

  @override
  Future<SupportTicket> createTicket({
    required String userId,
    required String userName,
    String? orderId,
    required IssueType issueType,
    required String subject,
    required String description,
    String? attachmentUrl,
  }) async {
    final ticketId = _uuid.v4();
    
    final ticketData = {
      'id': ticketId,
      'user_id': userId,
      'user_name': userName,
      'order_id': orderId,
      'issue_type': issueType.name,
      'subject': subject,
      'description': description,
      'status': 'open',
      'attachment_url': attachmentUrl,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('support_tickets').insert(ticketData);
    
    final response = await _supabaseClient
        .from('support_tickets')
        .select()
        .eq('id', ticketId)
        .single();
    
    return _ticketFromJson(response);
  }

  @override
  Future<SupportTicket> updateTicketStatus(String ticketId, TicketStatus status) async {
    await _supabaseClient
        .from('support_tickets')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', ticketId);
    
    final response = await _supabaseClient
        .from('support_tickets')
        .select()
        .eq('id', ticketId)
        .single();
    
    return _ticketFromJson(response);
  }

  @override
  Future<void> addAdminResponse(String ticketId, String response) async {
    await _supabaseClient
        .from('support_tickets')
        .update({
          'admin_response': response,
          'status': 'in_progress',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', ticketId);
  }

  @override
  Future<List<SupportTicket>> getAllTickets() async {
    final response = await _supabaseClient
        .from('support_tickets')
        .select()
        .order('created_at', ascending: false);
    
    return response.map((json) => _ticketFromJson(json)).toList();
  }

  SupportTicket _ticketFromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      userName: json['user_name'] as String? ?? '',
      orderId: json['order_id'] as String?,
      issueType: IssueType.values.firstWhere(
        (e) => e.name == json['issue_type'],
        orElse: () => IssueType.other,
      ),
      subject: json['subject'] as String,
      description: json['description'] as String,
      status: TicketStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TicketStatus.open,
      ),
      attachmentUrl: json['attachment_url'] as String?,
      adminResponse: json['admin_response'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
