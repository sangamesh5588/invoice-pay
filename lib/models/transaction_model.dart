enum TransactionType {
  send,
  receive,
  request,
}

enum TransactionStatus {
  pending,
  completed,
  failed,
  cancelled,
}

class TransactionModel {
  final String id;
  final String senderId;
  final String? receiverId;
  final String? receiverEmail;
  final String? receiverPhone;
  final double amount;
  final String? description;
  final TransactionType type;
  final TransactionStatus status;
  final String? upiTransactionId;
  final String? invoiceId;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel({
    required this.id,
    required this.senderId,
    this.receiverId,
    this.receiverEmail,
    this.receiverPhone,
    required this.amount,
    this.description,
    required this.type,
    required this.status,
    this.upiTransactionId,
    this.invoiceId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String?,
      receiverEmail: json['receiver_email'] as String?,
      receiverPhone: json['receiver_phone'] as String?,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.send,
      ),
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      upiTransactionId: json['upi_transaction_id'] as String?,
      invoiceId: json['invoice_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'receiver_email': receiverEmail,
      'receiver_phone': receiverPhone,
      'amount': amount,
      'description': description,
      'type': type.name,
      'status': status.name,
      'upi_transaction_id': upiTransactionId,
      'invoice_id': invoiceId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get displayAmount => '₹${amount.toStringAsFixed(2)}';
  
  String get statusText {
    switch (status) {
      case TransactionStatus.pending:
        return 'Pending';
      case TransactionStatus.completed:
        return 'Completed';
      case TransactionStatus.failed:
        return 'Failed';
      case TransactionStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get typeText {
    switch (type) {
      case TransactionType.send:
        return 'Sent';
      case TransactionType.receive:
        return 'Received';
      case TransactionType.request:
        return 'Requested';
    }
  }
}
