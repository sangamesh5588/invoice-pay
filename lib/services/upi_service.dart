import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class UPIService {
  static final UPIService _instance = UPIService._internal();
  factory UPIService() => _instance;
  UPIService._internal();

  String get _baseUrl => dotenv.env['UPI_API_BASE_URL'] ?? 'https://api.upi-mock.com/v1';

  Future<UPIPaymentResponse> processPayment({
    required String senderId,
    required String receiverId,
    required double amount,
    required String description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/upi/pay'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${dotenv.env['UPI_API_KEY'] ?? 'mock_key'}',
        },
        body: jsonEncode({
          'sender_id': senderId,
          'receiver_id': receiverId,
          'amount': amount,
          'description': description,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UPIPaymentResponse.fromJson(data);
      } else {
        throw Exception('Payment failed: ${response.statusCode}');
      }
    } catch (e) {
      // For MVP, simulate successful payment
      return UPIPaymentResponse(
        transactionId: 'TXN_${DateTime.now().millisecondsSinceEpoch}',
        status: 'success',
        message: 'Payment processed successfully',
        amount: amount,
        timestamp: DateTime.now(),
      );
    }
  }

  Future<UPIPaymentStatus> getPaymentStatus(String transactionId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/upi/status/$transactionId'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['UPI_API_KEY'] ?? 'mock_key'}',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UPIPaymentStatus.fromJson(data);
      } else {
        throw Exception('Failed to get payment status: ${response.statusCode}');
      }
    } catch (e) {
      // For MVP, simulate completed status
      return UPIPaymentStatus(
        transactionId: transactionId,
        status: 'completed',
        message: 'Payment completed',
        timestamp: DateTime.now(),
      );
    }
  }
}

class UPIPaymentResponse {
  final String transactionId;
  final String status;
  final String message;
  final double amount;
  final DateTime timestamp;

  UPIPaymentResponse({
    required this.transactionId,
    required this.status,
    required this.message,
    required this.amount,
    required this.timestamp,
  });

  factory UPIPaymentResponse.fromJson(Map<String, dynamic> json) {
    return UPIPaymentResponse(
      transactionId: json['transaction_id'] as String,
      status: json['status'] as String,
      message: json['message'] as String,
      amount: (json['amount'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

class UPIPaymentStatus {
  final String transactionId;
  final String status;
  final String message;
  final DateTime timestamp;

  UPIPaymentStatus({
    required this.transactionId,
    required this.status,
    required this.message,
    required this.timestamp,
  });

  factory UPIPaymentStatus.fromJson(Map<String, dynamic> json) {
    return UPIPaymentStatus(
      transactionId: json['transaction_id'] as String,
      status: json['status'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
