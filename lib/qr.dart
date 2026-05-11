import 'package:busbeenew/conductor/verifyticket.dart' as MyApp;
import 'package:busbeenew/home.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';

import 'package:dio/dio.dart';

class QRPaymentScreen extends StatefulWidget {
  final Map<String, dynamic> selectedBus;
  final DateTime selectedDate;
  final Map<String, dynamic> selectedSource;
  final Map<String, dynamic> selectedDestination;
  final int ticketCount;
  final double farePerTicket;
  final double totalFare;
  final VoidCallback onPaymentSuccess;

  const QRPaymentScreen({
    super.key,
    required this.selectedBus,
    required this.selectedDate,
    required this.selectedSource,
    required this.selectedDestination,
    required this.ticketCount,
    required this.farePerTicket,
    required this.totalFare,
    required this.onPaymentSuccess,
  });

  @override
  State<QRPaymentScreen> createState() => _QRPaymentScreenState();
}

class _QRPaymentScreenState extends State<QRPaymentScreen> {
  bool loading = false;

  Future<void> simulatePayment() async {
    setState(() => loading = true);

    // Simulate scanning & payment delay
    await Future.delayed(const Duration(seconds: 2));

    // Call the bookTicketAPI callback
    widget.onPaymentSuccess();

    setState(() => loading = false);

    // Navigate to Payment Success Screen
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentSuccessScreen(totalFare: widget.totalFare),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate("scan_qr_pay")),
        backgroundColor: MyApp.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // QR Box
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                size: 150,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 30),

            // Ticket Count Display
            Text(
              "${l10n.translate("tickets")}: ${widget.ticketCount}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Fare Details
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.white,
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.translate("fare_per_ticket")),
                        Text("₹${widget.farePerTicket.toStringAsFixed(2)}"),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.translate("total_fare")),
                        Text("₹${widget.totalFare.toStringAsFixed(2)}"),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Pay Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : simulatePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyApp.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        l10n.translate("simulate_scan_pay"),
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ====================================================================================
///                             PAYMENT SUCCESS SCREEN
/// ====================================================================================

class PaymentSuccessScreen extends StatelessWidget {
  final double totalFare;

  const PaymentSuccessScreen({super.key, required this.totalFare});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: MyApp.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(20),
                child: Icon(
                  Icons.check_circle,
                  size: 100,
                  color: MyApp.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.translate("payment_successful"),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "${l10n.translate("payment_success_msg")} ${totalFare.toStringAsFixed(2)} ${l10n.translate("was_successful")}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Go to Home Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PassengerHomePage(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyApp.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.translate("go_to_home"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
