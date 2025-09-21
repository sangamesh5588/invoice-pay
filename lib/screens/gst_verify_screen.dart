import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:invoice_pay/providers/auth_provider.dart';
import 'package:invoice_pay/routes/app_routes.dart';
import 'package:invoice_pay/utils/colors.dart';
import 'package:invoice_pay/utils/style.dart';

class GSTVerifyScreen extends StatefulWidget {
  const GSTVerifyScreen({super.key});

  @override
  State<GSTVerifyScreen> createState() => _GSTVerifyScreenState();
}

class _GSTVerifyScreenState extends State<GSTVerifyScreen> {
  final _gstinController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("GST Verification")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            Text(
              "Verify Your GST Number",
              style: AppStyles.titleMedium,
            ),
            const SizedBox(height: 30),
            TextFormField(
              controller: _gstinController,
              maxLength: 15,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.description_outlined),
                labelText: "Enter GSTIN",
                counterText: "",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (v) => v == null || v.length != 15
                  ? "GSTIN must be 15 characters"
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              "This ensures invoices are GST-compliant.",
              style: AppStyles.captionText,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed: authProvider.isLoading
                    ? null
                    : () async {
                        if (_gstinController.text.length == 15) {
                          try {
                            await authProvider.verifyGST(
                                _gstinController.text.toUpperCase());
                            Navigator.pushReplacementNamed(
                                context, AppRoutes.profileSetup);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text("Verification failed: $e")),
                            );
                          }
                        }
                      },
                child: authProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Verify"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _gstinController.dispose();
    super.dispose();
  }
}