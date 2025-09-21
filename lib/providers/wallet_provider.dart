import 'package:flutter/material.dart';
import '../models/wallet_model.dart';
import '../services/supabase_service.dart';

class WalletProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  WalletModel? _wallet;
  WalletModel? get wallet => _wallet;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadWallet(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _wallet = await _supabaseService.getUserWallet(userId);
      if (_wallet == null) {
        await _supabaseService.createWallet(userId);
        _wallet = await _supabaseService.getUserWallet(userId);
      }
    } catch (e) {
      _errorMessage = 'Failed to load wallet: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBalance(String userId, double newBalance) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.updateWalletBalance(userId, newBalance);
      await loadWallet(userId);
    } catch (e) {
      _errorMessage = 'Failed to update balance: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMoney(String userId, double amount) async {
    if (_wallet == null) return;
    
    final newBalance = _wallet!.balance + amount;
    await updateBalance(userId, newBalance);
  }

  Future<void> deductMoney(String userId, double amount) async {
    if (_wallet == null) return;
    
    final newBalance = _wallet!.balance - amount;
    if (newBalance < 0) {
      throw Exception('Insufficient balance');
    }
    await updateBalance(userId, newBalance);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
