class WalletModel {
  final String id;
  final double balance;
  final double lockedAmount;
  final String currency;
  WalletModel({
    required this.id,
    required this.balance,
    this.lockedAmount = 0.0,
    this.currency = 'INR',
  });
  // Add missing property
  String get displayLockedAmount => '₹';
  String get displayBalance => '₹';
  WalletModel copyWith({
    String? id,
    double? balance,
    double? lockedAmount,
    String? currency,
  }) {
    return WalletModel(
      id: id ?? this.id,
      balance: balance ?? this.balance,
      lockedAmount: lockedAmount ?? this.lockedAmount,
      currency: currency ?? this.currency,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'balance': balance,
      'locked_amount': lockedAmount,
      'currency': currency,
    };
  }
  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      balance: (json['balance'] ?? 0.0).toDouble(),
      lockedAmount: (json['locked_amount'] ?? 0.0).toDouble(),
      currency: json['currency'] ?? 'INR',
    );
  }
}
