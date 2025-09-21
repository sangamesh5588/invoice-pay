import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/user_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../models/invoice_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late SupabaseClient _client;
  SupabaseClient get client => _client;

  Future<void> initialize() async {
    await dotenv.load(fileName: ".env");
    
    _client = Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    ).client;
  }

  // Auth Methods
  Future<AuthResponse> signUpWithEmail(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // User Profile Methods
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      
      return UserModel.fromJson(response);
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  Future<void> createUserProfile(UserModel user) async {
    await _client.from('profiles').insert(user.toJson());
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    await _client
        .from('profiles')
        .update({
          ...updates,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  // Wallet Methods
  Future<WalletModel?> getUserWallet(String userId) async {
    try {
      final response = await _client
          .from('wallets')
          .select()
          .eq('user_id', userId)
          .single();
      
      return WalletModel.fromJson(response);
    } catch (e) {
      print('Error fetching wallet: $e');
      return null;
    }
  }

  Future<void> createWallet(String userId) async {
    await _client.from('wallets').insert({
      'user_id': userId,
      'balance': 0.0,
      'locked_amount': 0.0,
      'last_updated': DateTime.now().toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateWalletBalance(String userId, double newBalance) async {
    await _client
        .from('wallets')
        .update({
          'balance': newBalance,
          'last_updated': DateTime.now().toIso8601String(),
        })
        .eq('user_id', userId);
  }

  // Transaction Methods
  Future<List<TransactionModel>> getUserTransactions(String userId) async {
    try {
      final response = await _client
          .from('transactions')
          .select()
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => TransactionModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching transactions: $e');
      return [];
    }
  }

  Future<TransactionModel?> createTransaction(TransactionModel transaction) async {
    try {
      final response = await _client
          .from('transactions')
          .insert(transaction.toJson())
          .select()
          .single();
      
      return TransactionModel.fromJson(response);
    } catch (e) {
      print('Error creating transaction: $e');
      return null;
    }
  }

  Future<void> updateTransactionStatus(String transactionId, TransactionStatus status) async {
    await _client
        .from('transactions')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', transactionId);
  }

  // Invoice Methods
  Future<InvoiceModel?> createInvoice(InvoiceModel invoice) async {
    try {
      final response = await _client
          .from('invoices')
          .insert(invoice.toJson())
          .select()
          .single();
      
      return InvoiceModel.fromJson(response);
    } catch (e) {
      print('Error creating invoice: $e');
      return null;
    }
  }

  Future<List<InvoiceModel>> getUserInvoices(String userId) async {
    try {
      final response = await _client
          .from('invoices')
          .select()
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => InvoiceModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching invoices: $e');
      return [];
    }
  }

  // Realtime subscriptions
  RealtimeChannel subscribeToTransactions(String userId) {
    return _client
        .channel('user_transactions_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transactions',
          // filter: PostgresChangeFilter(
            // type: PostgresChangeFilterType.or,
            // filters: [
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'sender_id',
                value: userId,
              ),
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'receiver_id',
                value: userId,
              ),
            ],
          ),
          callback: (payload) {
            print('Transaction update: $payload');
          },
        )
        .subscribe();
  }

  RealtimeChannel subscribeToWallet(String userId) {
    return _client
        .channel('user_wallet_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'wallets',
          // filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            print('Wallet update: $payload');
          },
        )
        .subscribe();
  }
}
