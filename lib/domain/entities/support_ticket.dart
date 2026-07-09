import 'package:equatable/equatable.dart';

enum IssueType {
  wrongOrder,
  missingItems,
  qualityIssue,
  latePickup,
  other,
}

enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed,
}

class SupportTicket extends Equatable {
  final String id;
  final String? userId;
  final String userName;
  final String? orderId;
  final IssueType issueType;
  final String subject;
  final String description;
  final TicketStatus status;
  final String? attachmentUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminResponse;

  const SupportTicket({
    required this.id,
    this.userId,
    required this.userName,
    this.orderId,
    required this.issueType,
    required this.subject,
    required this.description,
    this.status = TicketStatus.open,
    this.attachmentUrl,
    required this.createdAt,
    required this.updatedAt,
    this.adminResponse,
  });

  String get issueTypeText {
    switch (issueType) {
      case IssueType.wrongOrder:
        return 'Wrong Order';
      case IssueType.missingItems:
        return 'Missing Items';
      case IssueType.qualityIssue:
        return 'Quality Issue';
      case IssueType.latePickup:
        return 'Late Pickup';
      case IssueType.other:
        return 'Other';
    }
  }

  String get statusText {
    switch (status) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
    }
  }

  SupportTicket copyWith({
    String? id,
    String? userId,
    String? userName,
    String? orderId,
    IssueType? issueType,
    String? subject,
    String? description,
    TicketStatus? status,
    String? attachmentUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? adminResponse,
  }) {
    return SupportTicket(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      orderId: orderId ?? this.orderId,
      issueType: issueType ?? this.issueType,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      status: status ?? this.status,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminResponse: adminResponse ?? this.adminResponse,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        orderId,
        issueType,
        subject,
        description,
        status,
        attachmentUrl,
        createdAt,
        updatedAt,
        adminResponse,
      ];
}
