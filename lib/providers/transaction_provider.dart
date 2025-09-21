import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/supabase_service.dart';
import '../services/upi_service.dart';

class TransactionProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final UPIService _upiService = UPIService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TransactionType _selectedFilter = TransactionType.send;
  TransactionType get selectedFilter => _selectedFilter;

  List<TransactionModel> get filteredTransactions {
    if (_selectedFilter == TransactionType.send) {
      return _transactions.where((t) => t.type == TransactionType.send).toList();
    } else if (_selectedFilter == TransactionType.receive) {
      return _transactions.where((t) => t.type == TransactionType.receive).toList();
    } else if (_selectedFilter == TransactionType.request) {
      return _transactions.where((t) => t.type == TransactionType.request).toList();
    }
    return _transactions;
  }

  void setFilter(TransactionType filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> loadTransactions(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _supabaseService.getUserTransactions(userId);
    } catch (e) {
      _errorMessage = 'Failed to load transactions: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TransactionModel?> sendMoney({
    required String senderId,
    required String receiverId,
    required double amount,
    required String description,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create transaction record
      final transaction = TransactionModel(
        id: '', // Will be set by database
        senderId: senderId,
        receiverId: receiverId,
        amount: amount,
        description: description,
        type: TransactionType.send,
        status: TransactionStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createdTransaction = await _supabaseService.createTransaction(transaction);
      if (createdTransaction == null) {
        throw Exception('Failed to create transaction');
      }

      // Process UPI payment
      final upiResponse = await _upiService.processPayment(
        senderId: senderId,
        receiverId: receiverId,
        amount: amount,
        description: description,
      );

      if (upiResponse.status == 'success') {
        // Update transaction status
        await _supabaseService.updateTransactionStatus(
          createdTransaction.id,
          TransactionStatus.completed,
        );

        // Reload transactions
        await loadTransactions(senderId);
        
        return createdTransaction.copyWith(
          status: TransactionStatus.completed,
          upiTransactionId: upiResponse.transactionId,
        );
      } else {
        await _supabaseService.updateTransactionStatus(
          createdTransaction.id,
          TransactionStatus.failed,
        );
        throw Exception('Payment failed: ${upiResponse.message}');
      }
    } catch (e) {
      _errorMessage = 'Failed to send money: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TransactionModel?> requestMoney({
    required String senderId,
    required String receiverId,
    required double amount,
    required String description,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final transaction = TransactionModel(
        id: '', // Will be set by database
        senderId: senderId,
        receiverId: receiverId,
        amount: amount,
        description: description,
        type: TransactionType.request,
        status: TransactionStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createdTransaction = await _supabaseService.createTransaction(transaction);
      if (createdTransaction != null) {
        await loadTransactions(senderId);
      }
      
      return createdTransaction;
    } catch (e) {
      _errorMessage = 'Failed to request money: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

extension TransactionModelExtension on TransactionModel {
  TransactionModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? receiverEmail,
    String? receiverPhone,
    double? amount,
    String? description,
    TransactionType? type,
    TransactionStatus? status,
    String? upiTransactionId,
    String? invoiceId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      receiverEmail: receiverEmail ?? this.receiverEmail,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      upiTransactionId: upiTransactionId ?? this.upiTransactionId,
      invoiceId: invoiceId ?? this.invoiceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
