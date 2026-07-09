import '../entities/support_ticket.dart';

abstract class SupportRepository {
  Future<List<SupportTicket>> getUserTickets(String userId);
  Future<SupportTicket?> getTicketById(String ticketId);
  Future<SupportTicket> createTicket({
    required String userId,
    required String userName,
    String? orderId,
    required IssueType issueType,
    required String subject,
    required String description,
    String? attachmentUrl,
  });
  Future<SupportTicket> updateTicketStatus(String ticketId, TicketStatus status);
  Future<void> addAdminResponse(String ticketId, String response);
  Future<List<SupportTicket>> getAllTickets();
}
