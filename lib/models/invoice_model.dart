class InvoiceModel {
  final String id;
  final String transactionId;
  final String senderId;
  final String? receiverId;
  final double amount;
  final double gstAmount;
  final double totalAmount;
  final String gstPercentage;
  final String? description;
  final String? pdfUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  InvoiceModel({
    required this.id,
    required this.transactionId,
    required this.senderId,
    this.receiverId,
    required this.amount,
    required this.gstAmount,
    required this.totalAmount,
    required this.gstPercentage,
    this.description,
    this.pdfUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String?,
      amount: (json['amount'] as num).toDouble(),
      gstAmount: (json['gst_amount'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      gstPercentage: json['gst_percentage'] as String,
      description: json['description'] as String?,
      pdfUrl: json['pdf_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'amount': amount,
      'gst_amount': gstAmount,
      'total_amount': totalAmount,
      'gst_percentage': gstPercentage,
      'description': description,
      'pdf_url': pdfUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get displayAmount => '₹${amount.toStringAsFixed(2)}';
  String get displayGstAmount => '₹${gstAmount.toStringAsFixed(2)}';
  String get displayTotalAmount => '₹${totalAmount.toStringAsFixed(2)}';
}
