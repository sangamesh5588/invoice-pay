import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:invoice_pay/providers/auth_provider.dart';
import 'package:invoice_pay/routes/app_routes.dart';
import 'package:invoice_pay/utils/style.dart';
import 'package:invoice_pay/widgets/bottom_nav_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Profile & Settings")),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("Personal Info"),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_outlined),
            title: const Text("Bank Accounts / Cards"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text("GST Info"),
            subtitle: Text(authProvider.isGstVerified
                ? "Verified ✅"
                : "Not Verified ⚠️"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text("Subscription / Premium Features"),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text("Support / Feedback"),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await authProvider.logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 3, onTap: (index) {}),
    );
  }
}
