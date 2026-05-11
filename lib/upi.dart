
import 'package:busbeenew/conductor/verifyticket.dart' as MyApp;
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';


class UpiPaymentScreen extends StatefulWidget {
  final Map<String, dynamic> selectedBus;
  final DateTime selectedDate;
  final Map<String, dynamic> selectedSource;
  final Map<String, dynamic> selectedDestination;
  final int ticketCount;
  final double farePerTicket;
  final double totalFare;
  final VoidCallback onPaymentSuccess;

  const UpiPaymentScreen({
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
  State<UpiPaymentScreen> createState() => _UpiPaymentScreenState();
}

class _UpiPaymentScreenState extends State<UpiPaymentScreen> {
  String selectedUpi = "Google Pay";

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(l10n.translate("upi_payment")),
        backgroundColor: MyApp.primaryColor,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// --------- Trip Details ---------
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate("trip_details"),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20, thickness: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${l10n.translate("bus")}:",
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          "${widget.selectedBus['bus_name']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${l10n.translate("time_label")}:",
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          "${widget.selectedDate.toLocal()}".split(' ')[0],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${l10n.translate("from")}:",
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          "${widget.selectedSource['stop_name']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${l10n.translate("to")}:",
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          "${widget.selectedDestination['stop_name']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${l10n.translate("tickets")}:",
                          style: const TextStyle(fontSize: 15),
                        ),
                        Text(
                          "${widget.ticketCount}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate("fare_details"),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 20, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.translate("fare_per_ticket")),
                                Text(
                                  "₹${widget.farePerTicket.toStringAsFixed(2)}",
                                ),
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
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// --------- UPI App Selection ---------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.translate("select_upi_app"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...["Google Pay", "PhonePe", "Paytm"].map(
                    (app) => RadioListTile(
                      value: app,
                      groupValue: selectedUpi,
                      activeColor: MyApp.primaryColor,
                      title: Text(app),
                      onChanged: (value) {
                        setState(() => selectedUpi = value!);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// --------- Confirm Payment Button ---------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyApp.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                ),
                onPressed: () async {
                  // Simulate Payment Success
                  await Future.delayed(const Duration(seconds: 1));

                  // Call bookTicketAPI from BusListScreen
                  widget.onPaymentSuccess();

                  // Navigate to Payment Success Screen
                  // if (!mounted) return;
                  // Navigator.pushReplacement(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) => const PaymentSuccessScreen(),
                  //   ),
                  // );
                },
                child: Text(
                  l10n.translate("confirm_payment"),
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
    );
  }
}
