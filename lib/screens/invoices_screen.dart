import 'package:flutter/material.dart';
import 'package:invoice_pay/routes/app_routes.dart';
import 'package:invoice_pay/utils/style.dart';
import 'package:invoice_pay/widgets/bottom_nav_bar.dart';

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Invoices")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search by Merchant / Date / Amount",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Filters
            Row(
              children: [
                FilterChip(label: const Text("Paid"), onSelected: (v) {}),
                const SizedBox(width: 8),
                FilterChip(label: const Text("GST Claimable"), onSelected: (v) {}),
              ],
            ),
            const SizedBox(height: 24),
            // Invoice List
            Expanded(
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey[200],
                        child: const Icon(Icons.receipt, size: 20),
                      ),
                      title: Text("Invoice #${1000 + index}"),
                      subtitle: Text("GST: 18% • ₹${(index + 1) * 1000}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.file_download_outlined),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.share_outlined),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.invoiceDetail);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 1, onTap: (index) {}),
    );
  }
}
