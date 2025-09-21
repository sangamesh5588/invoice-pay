import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _upiController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Send Money"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer3<AuthProvider, WalletProvider, TransactionProvider>(
        builder: (context, authProvider, walletProvider, transactionProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Wallet Balance Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Available Balance",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          walletProvider.wallet?.displayAvailableBalance ?? "₹0.00",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // UPI ID Field
                  CustomTextField(
                    label: "UPI ID or Phone Number",
                    hint: "Enter UPI ID or phone number",
                    controller: _upiController,
                    keyboardType: TextInputType.text,
                    prefixIcon: const Icon(Icons.payment),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter UPI ID or phone number';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Amount Field
                  CustomTextField(
                    label: "Amount",
                    hint: "Enter amount",
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.currency_rupee),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter amount';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null || amount <= 0) {
                        return 'Please enter a valid amount';
                      }
                      if (walletProvider.wallet != null && amount > walletProvider.wallet!.availableBalance) {
                        return 'Insufficient balance';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Description Field
                  CustomTextField(
                    label: "Description (Optional)",
                    hint: "Add a note",
                    controller: _descriptionController,
                    maxLines: 3,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Send Button
                  CustomButton(
                    text: "Send Money",
                    isLoading: transactionProvider.isLoading,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final amount = double.parse(_amountController.text);
                        
                        try {
                          // For MVP, we'll use a mock receiver ID
                          const mockReceiverId = "mock_receiver_123";
                          
                          await transactionProvider.sendMoney(
                            senderId: authProvider.user!.id,
                            receiverId: mockReceiverId,
                            amount: amount,
                            description: _descriptionController.text.isNotEmpty 
                                ? _descriptionController.text 
                                : "Payment via InvoicePay",
                          );
                          
                          // Update wallet balance
                          await walletProvider.deductMoney(
                            authProvider.user!.id,
                            amount,
                          );
                          
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Money sent successfully!"),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            context.pop();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Failed to send money: $e"),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Quick Amount Buttons
                  const Text(
                    "Quick Amount",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAmountButton("₹100"),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAmountButton("₹500"),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAmountButton("₹1000"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickAmountButton(String amount) {
    return OutlinedButton(
      onPressed: () {
        _amountController.text = amount.replaceAll('₹', '');
      },
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        amount,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _upiController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
