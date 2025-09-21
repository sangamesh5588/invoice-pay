import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';
import '../services/invoice_service.dart';
import '../models/invoice_model.dart';
import '../models/transaction_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final String invoiceId;
  
  const InvoiceDetailScreen({
    super.key,
    required this.invoiceId,
  });

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final InvoiceService _invoiceService = InvoiceService();
  
  InvoiceModel? _invoice;
  TransactionModel? _transaction;
  bool _isLoading = true;
  bool _isGeneratingPDF = false;

  @override
  void initState() {
    super.initState();
    _loadInvoiceDetails();
  }

  Future<void> _loadInvoiceDetails() async {
    try {
      // Load invoice details
      final invoices = await _supabaseService.getUserInvoices(
        Provider.of<AuthProvider>(context, listen: false).user!.id,
      );
      
      _invoice = invoices.firstWhere(
        (invoice) => invoice.id == widget.invoiceId,
        orElse: () => throw Exception('Invoice not found'),
      );

      // Load transaction details
      final transactions = await _supabaseService.getUserTransactions(
        Provider.of<AuthProvider>(context, listen: false).user!.id,
      );
      
      _transaction = transactions.firstWhere(
        (transaction) => transaction.id == _invoice!.transactionId,
        orElse: () => throw Exception('Transaction not found'),
      );

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load invoice: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _generateAndSharePDF() async {
    if (_invoice == null || _transaction == null) return;

    setState(() {
      _isGeneratingPDF = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final sender = authProvider.userProfile!;
      
      // For MVP, we'll use a mock receiver
      final receiver = authProvider.userProfile!; // In real app, get from transaction

      final pdfPath = await _invoiceService.generateInvoicePDF(
        invoice: _invoice!,
        transaction: _transaction!,
        sender: sender,
        receiver: receiver,
      );

      await _invoiceService.shareInvoice(pdfPath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invoice PDF generated and ready to share!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isGeneratingPDF = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Invoice Details"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_invoice != null)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _generateAndSharePDF,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _invoice == null
              ? const Center(
                  child: Text(
                    'Invoice not found',
                    style: TextStyle(fontSize: 16, color: AppColors.grey),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Invoice Header
                      _buildInvoiceHeader(),
                      const SizedBox(height: 20),
                      
                      // Invoice Details
                      _buildInvoiceDetails(),
                      const SizedBox(height: 20),
                      
                      // Transaction Details
                      if (_transaction != null) ...[
                        _buildTransactionDetails(),
                        const SizedBox(height: 20),
                      ],
                      
                      // GST Summary
                      _buildGSTSummary(),
                      const SizedBox(height: 20),
                      
                      // Action Buttons
                      _buildActionButtons(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInvoiceHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'INVOICE',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'INV-${_invoice!.id.substring(0, 8).toUpperCase()}',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'GST Compliant',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Invoice Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Invoice Number', 'INV-${_invoice!.id.substring(0, 8).toUpperCase()}'),
          _buildDetailRow('Date', _formatDate(_invoice!.createdAt)),
          _buildDetailRow('Status', 'Paid'),
          if (_invoice!.description != null)
            _buildDetailRow('Description', _invoice!.description!),
        ],
      ),
    );
  }

  Widget _buildTransactionDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transaction Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Transaction ID', _transaction!.id.substring(0, 8).toUpperCase()),
          _buildDetailRow('Type', _transaction!.typeText),
          _buildDetailRow('Amount', _transaction!.displayAmount),
          _buildDetailRow('Status', _transaction!.statusText),
          _buildDetailRow('Date', _formatDate(_transaction!.createdAt)),
        ],
      ),
    );
  }

  Widget _buildGSTSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GST Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Base Amount', _invoice!.displayAmount),
          _buildDetailRow('GST (${_invoice!.gstPercentage})', _invoice!.displayGstAmount),
          const Divider(),
          _buildDetailRow(
            'Total Amount',
            _invoice!.displayTotalAmount,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.primary : AppColors.onSurface,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.primary : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        CustomButton(
          text: "Download PDF",
          isLoading: _isGeneratingPDF,
          onPressed: _generateAndSharePDF,
          icon: Icons.download,
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: "Share Invoice",
          isOutlined: true,
          onPressed: _generateAndSharePDF,
          icon: Icons.share,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}