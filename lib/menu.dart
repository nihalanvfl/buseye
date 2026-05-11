import 'package:busbeenew/complaint.dart';
import 'package:busbeenew/conductor/verifyticket.dart' as MyApp;
import 'package:busbeenew/feedback.dart';
import 'package:busbeenew/loc.dart';

import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate("menu_title")),
        backgroundColor: MyApp.primaryColor,
      ),
      body: ListView(
        children: [
          // Register Complaint
          ListTile(
            leading: const Icon(Icons.report_problem, color: Colors.redAccent),
            title: Text(l10n.translate("register_complaint")),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ComplaintScreen()),
              );
            },
          ),
          const Divider(),

          // Feedback Screen
          ListTile(
            leading: const Icon(Icons.rate_review, color: Colors.orangeAccent),
            title: Text(l10n.translate("feedback_ratings")),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeedbackScreen()),
              );
            },
          ),
          const Divider(),

          // Multilingual
          ListTile(
            leading: const Icon(Icons.language, color: Colors.green),
            title: Text(l10n.translate("multilingual_support")),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Navigation could go here if there was a separate multilingual screen,
              // but language switching is already in profile/drawer.
            },
          ),
          const Divider(),
        ],
      ),
    );
  }
}
