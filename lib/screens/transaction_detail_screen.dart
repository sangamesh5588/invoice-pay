import 'package:flutter/material.dart';
class TransactionDetailScreen extends StatelessWidget {
  final String transactionId;
  const TransactionDetailScreen({
    Key? key,
    required this.transactionId,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
      ),
      body: Center(
        child: Text(
          'Transaction Details for: ',
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
