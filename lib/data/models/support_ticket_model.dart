import '../../domain/entities/support_ticket.dart';

class SupportTicketModel extends SupportTicket {
  const SupportTicketModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.orderId,
    required super.issueType,
    required super.subject,
    required super.description,
    super.status,
    super.attachmentUrl,
    required super.createdAt,
    required super.updatedAt,
    super.adminResponse,
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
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
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      adminResponse: json['admin_response'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'order_id': orderId,
      'issue_type': issueType.name,
      'subject': subject,
      'description': description,
      'status': status.name,
      'attachment_url': attachmentUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'admin_response': adminResponse,
    };
  }

  factory SupportTicketModel.fromEntity(SupportTicket ticket) {
    return SupportTicketModel(
      id: ticket.id,
      userId: ticket.userId,
      userName: ticket.userName,
      orderId: ticket.orderId,
      issueType: ticket.issueType,
      subject: ticket.subject,
      description: ticket.description,
      status: ticket.status,
      attachmentUrl: ticket.attachmentUrl,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
      adminResponse: ticket.adminResponse,
    );
  }
}
