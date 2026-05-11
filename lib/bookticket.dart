// import 'dart:convert';

// import 'package:busbeenew/API/registerAPI.dart';
// import 'package:busbeenew/home.dart';
// import 'package:busbeenew/loc.dart';
// import 'package:busbeenew/qr.dart';
// import 'package:busbeenew/upi.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// class SearchBusStopScreen extends StatefulWidget {
//   const SearchBusStopScreen({super.key});

//   @override
//   State<SearchBusStopScreen> createState() => _SearchBusStopScreenState();
// }

// class _SearchBusStopScreenState extends State<SearchBusStopScreen> {
//   static const Color primaryColor = Color(0xFFF07B11);

//   final TextEditingController searchController = TextEditingController();
//   final Dio dio = Dio();

//   List<Map<String, dynamic>> busRoutes = [];
//   bool isLoading = false;

//   Future<void> fetchBusStops(String keyword) async {
//     if (keyword.trim().isEmpty) {
//       setState(() => busRoutes.clear());
//       return;
//     }

//     setState(() => isLoading = true);

//     try {
//       final response = await dio.get(
//         "$baseurl/FetchRoutesByStop",
//         queryParameters: {"Stopname": keyword},
//       );

//       if (response.statusCode == 200) {
//         setState(() {
//           busRoutes = List<Map<String, dynamic>>.from(
//             response.data["routes"] ?? [],
//           );
//         });
//       }
//     } catch (e) {
//       print("❌ Error: $e");
//     }

//     setState(() => isLoading = false);
//   }

//   Future<void> fetchBuses(int routeId) async {
//     try {
//       final response = await dio.get("$baseurl/ViewBusByRoute/$routeId");
//       print(response.data);
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => BusListScreen(
//             data: {
//               "buses": List<Map<String, dynamic>>.from(response.data["buses"]),
//               "stops": List<Map<String, dynamic>>.from(response.data["stops"]),
//               "timetable": List<Map<String, dynamic>>.from(
//                 response.data["timetable"],
//               ),
//             },
//           ),
//         ),
//       );
//     } catch (e) {
//       print("❌ Error fetching buses: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalization.of(context);
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text(l10n.translate("search_bus_route")),
//         backgroundColor: primaryColor,
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: searchController,
//               onChanged: fetchBusStops,
//               decoration: InputDecoration(
//                 prefixIcon: const Icon(Icons.search, color: primaryColor),
//                 hintText: l10n.translate("search_by_stop_name"),
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(14),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),

//             isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : Expanded(
//                     child: busRoutes.isEmpty
//                         ? Center(
//                             child: Text(
//                               l10n.translate("type_to_search_bus_routes"),
//                               style: const TextStyle(color: Colors.grey),
//                             ),
//                           )
//                         : ListView.separated(
//                             itemCount: busRoutes.length,
//                             separatorBuilder: (_, __) => const Divider(),
//                             itemBuilder: (context, index) {
//                               final route = busRoutes[index];
//                               return ListTile(
//                                 leading: const Icon(
//                                   Icons.directions_bus,
//                                   color: primaryColor,
//                                 ),
//                                 title: Text(
//                                   "${route['Source']} → ${route['Destination']}",
//                                 ),
//                                 subtitle: Text("Route ID: ${route['id']}"),
//                                 onTap: () => fetchBuses(route["id"]),
//                               );
//                             },
//                           ),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class BusListScreen extends StatefulWidget {
//   final Map<String, dynamic> data;

//   const BusListScreen({super.key, required this.data});

//   @override
//   State<BusListScreen> createState() => _BusListScreenState();
// }

// class _BusListScreenState extends State<BusListScreen>
//     with SingleTickerProviderStateMixin {
//   static const Color primaryColor = Color(0xFFF07B11);
//   final Dio dio = Dio();

//   double walletBalance = 0; // Initialize to 0 instead of 200

//   Map<String, dynamic>? selectedBus;
//   DateTime? selectedDate;
//   String? selectedSource;
//   String? selectedDestination;

//   double farePerTicket = 0;
//   double totalFare = 0;

//   late AnimationController fadeCtrl;
//   late Animation<double> fadeAnim;

//   @override
//   void initState() {
//     super.initState();

//     fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );

//     fadeAnim = CurvedAnimation(parent: fadeCtrl, curve: Curves.easeInOut);
//     fadeCtrl.forward();

//     // Fetch initial wallet balance
//     _fetchWalletBalance();
//   }

//   @override
//   void dispose() {
//     fadeCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchWalletBalance() async {
//     try {
//       final response = await dio.get(
//         "$baseurl/WalletAPI/$LID", // Replace with your actual API endpoint
//         // queryParameters: {"user_id": LID},
//       );

//       if (response.statusCode == 200) {
//         final data = response.data;
//         setState(() {
//           walletBalance = (data["Amount"] as num).toDouble();
//         });
//       }
//     } catch (e) {
//       print("Error fetching wallet balance: $e");
//       // Keep the default 0 value if API fails
//     }
//   }

//   /// ====================== CHECK WALLET BALANCE ======================
//   Future<bool> _checkWalletBalance(int ticketCount) async {
//     // First fetch the latest wallet balance
//     await _fetchWalletBalance();

//     // Calculate total fare
//     totalFare = farePerTicket * ticketCount;

//     if (walletBalance < totalFare) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Insufficient wallet balance! "
//             "Required: ₹${totalFare.toStringAsFixed(2)}, "
//             "Available: ₹${walletBalance.toStringAsFixed(2)}",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return false;
//     }

//     return true;
//   }

//   Future<void> pickDate() async {
//     final now = DateTime.now();
//     final picked = await showDatePicker(
//       context: context,
//       firstDate: now,
//       lastDate: now.add(const Duration(days: 30)),
//       initialDate: selectedDate ?? now,
//     );

//     if (picked != null) {
//       setState(() => selectedDate = picked);
//     }
//   }

//   /// ====================== GET FARE FROM API ======================
//   Future<void> fetchFare() async {
//     if (selectedBus == null ||
//         selectedSource == null ||
//         selectedDestination == null)
//       return;

//     final busId = selectedBus!["bus_id"];
//     final sourceStop = widget.data["stops"].firstWhere(
//       (s) => s["stop_name"] == selectedSource,
//       orElse: () => <String, dynamic>{},
//     );
//     final destStop = widget.data["stops"].firstWhere(
//       (s) => s["stop_name"] == selectedDestination,
//       orElse: () => <String, dynamic>{},
//     );

//     if (sourceStop.isEmpty || destStop.isEmpty) return;

//     try {
//       final response = await dio.get(
//         "$baseurl/BookTicketAPI",
//         data: {
//           "bus_id": busId,
//           "source_stop_id": sourceStop["stop_id"],
//           "destination_stop_id": destStop["stop_id"],
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = response.data;
//         setState(() {
//           farePerTicket = (data["fare_per_ticket"] as num).toDouble();
//         });
//       }
//     } catch (e) {
//       print("Error fetching fare: $e");
//     }
//   }

//   /// ====================== PAYMENT FLOW ======================
//   void goToPaymentScreen(String method, int ticketCount) async {
//     if (selectedBus == null ||
//         selectedDate == null ||
//         selectedSource == null ||
//         selectedDestination == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Please fill all details")));
//       return;
//     }

//     // Fetch fare first
//     await fetchFare();

//     totalFare = farePerTicket * ticketCount;

//     Map<String, dynamic> getStopMap(String stopName) {
//       return (widget.data["stops"] as List).firstWhere(
//         (s) => s["stop_name"] == stopName,
//         orElse: () => <String, dynamic>{},
//       );
//     }

//     final sourceMap = getStopMap(selectedSource!);
//     final destMap = getStopMap(selectedDestination!);

//     if (method == "UPI") {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => UpiPaymentScreen(
//             selectedBus: selectedBus!,
//             selectedDate: selectedDate!,
//             selectedSource: sourceMap,
//             selectedDestination: destMap,
//             ticketCount: ticketCount,
//             farePerTicket: farePerTicket,
//             totalFare: totalFare,
//             onPaymentSuccess: () => bookTicketAPI(ticketCount, method),
//           ),
//         ),
//       );
//     } else if (method == "QR") {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => QRPaymentScreen(
//             selectedBus: selectedBus!,
//             selectedDate: selectedDate!,
//             selectedSource: sourceMap,
//             selectedDestination: destMap,
//             ticketCount: ticketCount,
//             farePerTicket: farePerTicket,
//             totalFare: totalFare,
//             onPaymentSuccess: () => bookTicketAPI(ticketCount, method),
//           ),
//         ),
//       );
//     } else if (method == "Wallet") {
//       // Check wallet balance before proceeding
//       final hasSufficientBalance = await _checkWalletBalance(ticketCount);
//       if (hasSufficientBalance) {
//         bookTicketAPI(ticketCount, method);
//       }
//     }
//   }

//   void askTicketCount(String method) {
//     final ctrl = TextEditingController();
//     final l10n = AppLocalization.of(context);

//     showDialog(
//       context: context,
//       builder: (_) => ScaleTransition(
//         scale: fadeAnim,
//         child: AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           title: Text(l10n.translate("number_of_tickets")),
//           content: TextField(
//             controller: ctrl,
//             keyboardType: TextInputType.number,
//             decoration: InputDecoration(
//               prefixIcon: const Icon(Icons.confirmation_number),
//               hintText: l10n.translate("enter_tickets"),
//               border: const OutlineInputBorder(),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(l10n.translate("cancel")),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 int count = int.tryParse(ctrl.text) ?? 0;
//                 if (count <= 0) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("Enter valid ticket count")),
//                   );
//                   return;
//                 }

//                 Navigator.pop(context);

//                 // For wallet payment, show loading while checking balance
//                 if (method == "Wallet") {
//                   showDialog(
//                     context: context,
//                     barrierDismissible: false,
//                     builder: (_) =>
//                         const Center(child: CircularProgressIndicator()),
//                   );

//                   goToPaymentScreen(method, count);

//                   Navigator.pop(context); // Close loading dialog
//                 } else {
//                   goToPaymentScreen(method, count);
//                 }
//               },
//               style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
//               child: Text(l10n.translate("continue_label")),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ====================== BOOK TICKET API ======================
//   Future<void> bookTicketAPI(int ticketCount, String method) async {
//     final l10n = AppLocalization.of(context);
//     if (selectedBus == null ||
//         selectedDate == null ||
//         selectedSource == null ||
//         selectedDestination == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Please fill all details")));
//       return;
//     }

//     int? getStopId(String name) {
//       final stop = (widget.data["stops"] as List).firstWhere(
//         (s) => s["stop_name"] == name,
//         orElse: () => <String, dynamic>{},
//       );

//       if (stop.isEmpty) return null;
//       return stop["stop_id"];
//     }

//     final sourceId = getStopId(selectedSource!);
//     final destId = getStopId(selectedDestination!);

//     if (sourceId == null || destId == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Invalid stops selected")));
//       return;
//     }

//     final busId = selectedBus!["bus_id"];
//     final dateStr = DateFormat("yyyy-MM-dd").format(selectedDate!);

//     final data = {
//       "bus_id": busId,
//       "source_stop_id": sourceId,
//       "destination_stop_id": destId,
//       "date": dateStr,
//       "count": ticketCount,
//       "user_id": LID,
//       "payment_method": method,
//       "payment_status": "Success",
//     };

//     try {
//       final response = await dio.post("$baseurl/BookTicketAPI", data: data);
//       final res = response.data;

//       showDialog(
//         context: context,
//         builder: (_) {
//           final qrBytes = base64Decode(res["qr_code"] ?? "");

//           return AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(18),
//             ),
//             title: Text("🎟 ${l10n.translate("ticket_booked_successfully")}"),
//             content: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("${l10n.translate("ticket_no")}: ${res['ticket_no']}"),
//                   Text(
//                     "${l10n.translate("bus")}: ${selectedBus!['bus_name']} (${selectedBus!['bus_no']})",
//                   ),
//                   Text("${l10n.translate("from")}: ${res['source']}"),
//                   Text("${l10n.translate("to")}: ${res['destination']}"),
//                   Text(
//                     "${l10n.translate("distance")}: ${res['distance_km']} KM",
//                   ),
//                   Text(
//                     "${l10n.translate("fare_per_ticket_label")}: ₹${res['fare_per_ticket']}",
//                   ),
//                   Text(
//                     "${l10n.translate("total_fare_label")}: ₹${res['total_fare']}",
//                   ),
//                   const SizedBox(height: 15),
//                   if (qrBytes.isNotEmpty)
//                     Center(
//                       child: Image.memory(qrBytes, width: 180, height: 180),
//                     )
//                   else
//                     const Text("QR Code not available"),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 child: Text(l10n.translate("ok")),
//                 onPressed: () => Navigator.pushAndRemoveUntil(
//                   context,
//                   MaterialPageRoute(builder: (context) => PassengerHomePage()),
//                   (route) => false,
//                 ),
//               ),
//             ],
//           );
//         },
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalization.of(context);
//     final buses = widget.data["buses"] ?? [];
//     final stops = widget.data["stops"] ?? [];
//     final timetable = widget.data["timetable"] ?? [];

//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F4F4),
//       appBar: AppBar(
//         title: Text(l10n.translate("bus_booking")),
//         backgroundColor: primaryColor,
//         elevation: 4,
//         centerTitle: true,
//       ),
//       body: FadeTransition(
//         opacity: fadeAnim,
//         child: ListView.builder(
//           itemCount: buses.length,
//           padding: const EdgeInsets.all(12),
//           itemBuilder: (context, index) {
//             final bus = buses[index];

//             return AnimatedContainer(
//               duration: const Duration(milliseconds: 400),
//               margin: const EdgeInsets.only(bottom: 18),
//               padding: const EdgeInsets.all(18),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(22),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.08),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(16),
//                         child: Image.network(
//                           "$baseurl${bus['bus_Photo']}",
//                           height: 80,
//                           width: 80,
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               bus["bus_name"],
//                               style: const TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             Text(
//                               "${l10n.translate("bus_no")}: ${bus['bus_no']}",
//                             ),
//                             Text(
//                               "${l10n.translate("time_label")}: ${bus['Start_Time']} - ${bus['End_Time']}",
//                               style: const TextStyle(color: Colors.black54),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),

//                   /// SOURCE
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(l10n.translate("source")),
//                   ),
//                   dropdown(stops, selectedSource, (v) {
//                     setState(() {
//                       selectedSource = v;
//                       fetchFare();
//                     });
//                   }),
//                   const SizedBox(height: 8),
//                   showTime(
//                         timetable.firstWhere(
//                           (t) =>
//                               t["stop_name"] == selectedSource &&
//                               t["bus_id"].toString() ==
//                                   bus["bus_id"].toString(),
//                           orElse: () => <String, dynamic>{},
//                         ),
//                         Colors.orange,
//                       ) ??
//                       const SizedBox(),
//                   const SizedBox(height: 20),

//                   /// DESTINATION
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(l10n.translate("destination")),
//                   ),
//                   dropdown(stops, selectedDestination, (v) {
//                     setState(() {
//                       selectedDestination = v;
//                       fetchFare();
//                     });
//                   }),
//                   const SizedBox(height: 8),
//                   showTime(
//                         timetable.firstWhere(
//                           (t) =>
//                               t["stop_name"] == selectedDestination &&
//                               t["bus_id"].toString() ==
//                                   bus["bus_id"].toString(),
//                           orElse: () => <String, dynamic>{},
//                         ),
//                         Colors.green,
//                       ) ??
//                       const SizedBox(),
//                   const SizedBox(height: 20),

//                   /// SELECT DATE
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.calendar_today),
//                     label: Text(
//                       selectedBus == bus && selectedDate != null
//                           ? DateFormat("dd MMM yyyy").format(selectedDate!)
//                           : l10n.translate("select_travel_date"),
//                     ),
//                     onPressed: () {
//                       setState(() => selectedBus = bus);
//                       pickDate();
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: primaryColor,
//                       minimumSize: const Size(double.infinity, 48),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   /// PAYMENT BUTTONS
//                   if (selectedBus == bus)
//                     Column(
//                       children: [
//                         if (farePerTicket > 0)
//                           Padding(
//                             padding: const EdgeInsets.only(bottom: 12),
//                             child: Text(
//                               "${l10n.translate("fare_per_ticket_label")}: ₹${farePerTicket.toStringAsFixed(2)}",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 16,
//                               ),
//                             ),
//                           ),
//                         Row(
//                           children: [
//                             payButton(
//                               "${l10n.translate("wallet")} (₹${walletBalance.toStringAsFixed(2)})",
//                               Colors.deepOrange,
//                               () => askTicketCount("Wallet"),
//                             ),
//                             const SizedBox(width: 8),
//                             payButton(
//                               l10n.translate("upi"),
//                               Colors.green,
//                               () => askTicketCount("UPI"),
//                             ),
//                             const SizedBox(width: 8),
//                             payButton(
//                               l10n.translate("qr"),
//                               Colors.blue,
//                               () => askTicketCount("QR"),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget dropdown(List stops, String? value, Function(String?) onChange) {
//     final l10n = AppLocalization.of(context);
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 300),
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.black12),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: value,
//           hint: Text(l10n.translate("select")),
//           isExpanded: true,
//           items: stops.map<DropdownMenuItem<String>>((s) {
//             return DropdownMenuItem(
//               value: s["stop_name"],
//               child: Text(s["stop_name"]),
//             );
//           }).toList(),
//           onChanged: onChange,
//         ),
//       ),
//     );
//   }

//   Widget? showTime(Map data, Color color) {
//     if (data.isEmpty) return null;

//     return Row(
//       children: [
//         Icon(Icons.access_time, color: color, size: 18),
//         const SizedBox(width: 6),
//         Text(
//           data["time"] ?? "",
//           style: TextStyle(fontWeight: FontWeight.w600, color: color),
//         ),
//       ],
//     );
//   }

//   Widget payButton(String text, Color color, VoidCallback onTap) {
//     return Expanded(
//       child: ElevatedButton(
//         onPressed: onTap,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           minimumSize: const Size(0, 48),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//         ),
//         child: Text(text, style: const TextStyle(fontSize: 13)),
//       ),
//     );
//   }
// }


import 'dart:convert';

import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/home.dart';
import 'package:busbeenew/loc.dart';
import 'package:busbeenew/qr.dart';
import 'package:busbeenew/upi.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SearchBusStopScreen extends StatefulWidget {
  const SearchBusStopScreen({super.key});

  @override
  State<SearchBusStopScreen> createState() => _SearchBusStopScreenState();
}

class _SearchBusStopScreenState extends State<SearchBusStopScreen> {
  static const Color primaryColor = Color(0xFFF07B11);

  final TextEditingController searchController = TextEditingController();
  final Dio dio = Dio();

  List<Map<String, dynamic>> busRoutes = [];
  bool isLoading = false;

  Future<void> fetchBusStops(String keyword) async {
    if (keyword.trim().isEmpty) {
      setState(() => busRoutes.clear());
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await dio.get(
        "$baseurl/FetchRoutesByStop",
        queryParameters: {"Stopname": keyword},
      );

      if (response.statusCode == 200) {
        setState(() {
          busRoutes = List<Map<String, dynamic>>.from(
            response.data["routes"] ?? [],
          );
        });
      }
    } catch (e) {
      print("❌ Error: $e");
    }

    setState(() => isLoading = false);
  }

  Future<void> fetchBuses(int routeId) async {
    try {
      final response = await dio.get("$baseurl/ViewBusByRoute/$routeId");
      print(response.data);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BusListScreen(
            data: {
              "buses": List<Map<String, dynamic>>.from(response.data["buses"]),
              "stops": List<Map<String, dynamic>>.from(response.data["stops"]),
              "timetable": List<Map<String, dynamic>>.from(
                response.data["timetable"],
              ),
            },
          ),
        ),
      );
    } catch (e) {
      print("❌ Error fetching buses: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(l10n.translate("search_bus_route")),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: fetchBusStops,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: primaryColor),
                hintText: l10n.translate("search_by_stop_name"),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Expanded(
                    child: busRoutes.isEmpty
                        ? Center(
                            child: Text(
                              l10n.translate("type_to_search_bus_routes"),
                              style: const TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            itemCount: busRoutes.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final route = busRoutes[index];
                              return ListTile(
                                leading: const Icon(
                                  Icons.directions_bus,
                                  color: primaryColor,
                                ),
                                title: Text(
                                  "${route['Source']} → ${route['Destination']}",
                                ),
                                subtitle: Text("Route ID: ${route['id']}"),
                                onTap: () => fetchBuses(route["id"]),
                              );
                            },
                          ),
                  ),
          ],
        ),
      ),
    );
  }
}

class BusListScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const BusListScreen({super.key, required this.data});

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFFF07B11);
  final Dio dio = Dio();

  double walletBalance = 0; // Initialize to 0 instead of 200

  Map<String, dynamic>? selectedBus;
  DateTime? selectedDate;
  
  // Store selections per bus
  Map<int, String?> busSourceSelections = {};
  Map<int, String?> busDestinationSelections = {};
  Map<int, double> busFares = {};

  late AnimationController fadeCtrl;
  late Animation<double> fadeAnim;

  @override
  void initState() {
    super.initState();

    fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    fadeAnim = CurvedAnimation(parent: fadeCtrl, curve: Curves.easeInOut);
    fadeCtrl.forward();

    // Fetch initial wallet balance
    _fetchWalletBalance();
  }

  @override
  void dispose() {
    fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchWalletBalance() async {
    try {
      final response = await dio.get(
        "$baseurl/WalletAPI/$LID", // Replace with your actual API endpoint
        // queryParameters: {"user_id": LID},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          walletBalance = (data["Amount"] as num).toDouble();
        });
      }
    } catch (e) {
      print("Error fetching wallet balance: $e");
      // Keep the default 0 value if API fails
    }
  }

  /// ====================== CHECK WALLET BALANCE ======================
  Future<bool> _checkWalletBalance(int busId, int ticketCount) async {
    // First fetch the latest wallet balance
    await _fetchWalletBalance();

    // Calculate total fare
    final totalFare = (busFares[busId] ?? 0) * ticketCount;

    if (walletBalance < totalFare) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Insufficient wallet balance! "
            "Required: ₹${totalFare.toStringAsFixed(2)}, "
            "Available: ₹${walletBalance.toStringAsFixed(2)}",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: selectedDate ?? now,
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  /// ====================== GET FARE FROM API ======================
  Future<void> fetchFare(int busId, String? source, String? destination) async {
    if (source == null || destination == null) return;

    final sourceStop = widget.data["stops"].firstWhere(
      (s) => s["stop_name"] == source,
      orElse: () => <String, dynamic>{},
    );
    final destStop = widget.data["stops"].firstWhere(
      (s) => s["stop_name"] == destination,
      orElse: () => <String, dynamic>{},
    );

    if (sourceStop.isEmpty || destStop.isEmpty) return;

    try {
      final response = await dio.get(
        "$baseurl/BookTicketAPI",
        data: {
          "bus_id": busId,
          "source_stop_id": sourceStop["stop_id"],
          "destination_stop_id": destStop["stop_id"],
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          busFares[busId] = (data["fare_per_ticket"] as num).toDouble();
        });
      }
    } catch (e) {
      print("Error fetching fare: $e");
    }
  }

  /// ====================== PAYMENT FLOW ======================
  void goToPaymentScreen(Map<String, dynamic> bus, String method, int ticketCount) async {
    final busId = bus["bus_id"];
    final source = busSourceSelections[busId];
    final destination = busDestinationSelections[busId];

    if (selectedDate == null || source == null || destination == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all details")));
      return;
    }

    // Fetch fare first
    await fetchFare(busId, source, destination);

    final totalFare = (busFares[busId] ?? 0) * ticketCount;

    Map<String, dynamic> getStopMap(String stopName) {
      return (widget.data["stops"] as List).firstWhere(
        (s) => s["stop_name"] == stopName,
        orElse: () => <String, dynamic>{},
      );
    }

    final sourceMap = getStopMap(source);
    final destMap = getStopMap(destination);

    if (method == "UPI") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UpiPaymentScreen(
            selectedBus: bus,
            selectedDate: selectedDate!,
            selectedSource: sourceMap,
            selectedDestination: destMap,
            ticketCount: ticketCount,
            farePerTicket: busFares[busId] ?? 0,
            totalFare: totalFare,
            onPaymentSuccess: () => bookTicketAPI(bus, ticketCount, method),
          ),
        ),
      );
    } else if (method == "QR") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QRPaymentScreen(
            selectedBus: bus,
            selectedDate: selectedDate!,
            selectedSource: sourceMap,
            selectedDestination: destMap,
            ticketCount: ticketCount,
            farePerTicket: busFares[busId] ?? 0,
            totalFare: totalFare,
            onPaymentSuccess: () => bookTicketAPI(bus, ticketCount, method),
          ),
        ),
      );
    } else if (method == "Wallet") {
      // Check wallet balance before proceeding
      final hasSufficientBalance = await _checkWalletBalance(busId, ticketCount);
      if (hasSufficientBalance) {
        bookTicketAPI(bus, ticketCount, method);
      }
    }
  }

  void askTicketCount(Map<String, dynamic> bus, String method) {
    final ctrl = TextEditingController();
    final l10n = AppLocalization.of(context);

    showDialog(
      context: context,
      builder: (_) => ScaleTransition(
        scale: fadeAnim,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(l10n.translate("number_of_tickets")),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.confirmation_number),
              hintText: l10n.translate("enter_tickets"),
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.translate("cancel")),
            ),
            ElevatedButton(
              onPressed: () async {
                int count = int.tryParse(ctrl.text) ?? 0;
                if (count <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Enter valid ticket count")),
                  );
                  return;
                }

                Navigator.pop(context);

                // For wallet payment, show loading while checking balance
                if (method == "Wallet") {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                        const Center(child: CircularProgressIndicator()),
                  );

                  goToPaymentScreen(bus, method, count);

                  Navigator.pop(context); // Close loading dialog
                } else {
                  goToPaymentScreen(bus, method, count);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: Text(l10n.translate("continue_label")),
            ),
          ],
        ),
      ),
    );
  }

  /// ====================== BOOK TICKET API ======================
  Future<void> bookTicketAPI(Map<String, dynamic> bus, int ticketCount, String method) async {
    final l10n = AppLocalization.of(context);
    final busId = bus["bus_id"];
    final source = busSourceSelections[busId];
    final destination = busDestinationSelections[busId];

    if (selectedDate == null || source == null || destination == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all details")));
      return;
    }

    int? getStopId(String name) {
      final stop = (widget.data["stops"] as List).firstWhere(
        (s) => s["stop_name"] == name,
        orElse: () => <String, dynamic>{},
      );

      if (stop.isEmpty) return null;
      return stop["stop_id"];
    }

    final sourceId = getStopId(source);
    final destId = getStopId(destination);

    if (sourceId == null || destId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid stops selected")));
      return;
    }

    final dateStr = DateFormat("yyyy-MM-dd").format(selectedDate!);

    final data = {
      "bus_id": busId,
      "source_stop_id": sourceId,
      "destination_stop_id": destId,
      "date": dateStr,
      "count": ticketCount,
      "user_id": LID,
      "payment_method": method,
      "payment_status": "Success",
    };

    try {
      final response = await dio.post("$baseurl/BookTicketAPI", data: data);
      final res = response.data;

      showDialog(
        context: context,
        builder: (_) {
          final qrBytes = base64Decode(res["qr_code"] ?? "");

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text("🎟 ${l10n.translate("ticket_booked_successfully")}"),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${l10n.translate("ticket_no")}: ${res['ticket_no']}"),
                  Text(
                    "${l10n.translate("bus")}: ${bus['bus_name']} (${bus['bus_no']})",
                  ),
                  Text("${l10n.translate("from")}: ${res['source']}"),
                  Text("${l10n.translate("to")}: ${res['destination']}"),
                  Text(
                    "${l10n.translate("distance")}: ${res['distance_km']} KM",
                  ),
                  Text(
                    "${l10n.translate("fare_per_ticket_label")}: ₹${res['fare_per_ticket']}",
                  ),
                  Text(
                    "${l10n.translate("total_fare_label")}: ₹${res['total_fare']}",
                  ),
                  const SizedBox(height: 15),
                  if (qrBytes.isNotEmpty)
                    Center(
                      child: Image.memory(qrBytes, width: 180, height: 180),
                    )
                  else
                    const Text("QR Code not available"),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: Text(l10n.translate("ok")),
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => PassengerHomePage()),
                  (route) => false,
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Booking failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final buses = widget.data["buses"] ?? [];
    final stops = widget.data["stops"] ?? [];
    final timetable = widget.data["timetable"] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        title: Text(l10n.translate("bus_booking")),
        backgroundColor: primaryColor,
        elevation: 4,
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: fadeAnim,
        child: ListView.builder(
          itemCount: buses.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final bus = buses[index];
            final busId = bus["bus_id"];

            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          "$baseurl${bus['bus_Photo']}",
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bus["bus_name"],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "${l10n.translate("bus_no")}: ${bus['bus_no']}",
                            ),
                            Text(
                              "${l10n.translate("time_label")}: ${bus['Start_Time']} - ${bus['End_Time']}",
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// SOURCE
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.translate("source")),
                  ),
                  dropdown(
                    stops,
                    busSourceSelections[busId],
                    (v) {
                      setState(() {
                        busSourceSelections[busId] = v;
                        fetchFare(busId, v, busDestinationSelections[busId]);
                      });
                    },
                    busId,
                  ),
                  const SizedBox(height: 8),
                  showTime(
                        timetable.firstWhere(
                          (t) =>
                              t["stop_name"] == busSourceSelections[busId] &&
                              t["bus_id"].toString() ==
                                  busId.toString(),
                          orElse: () => <String, dynamic>{},
                        ),
                        Colors.orange,
                      ) ??
                      const SizedBox(),
                  const SizedBox(height: 20),

                  /// DESTINATION
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.translate("destination")),
                  ),
                  dropdown(
                    stops,
                    busDestinationSelections[busId],
                    (v) {
                      setState(() {
                        busDestinationSelections[busId] = v;
                        fetchFare(busId, busSourceSelections[busId], v);
                      });
                    },
                    busId,
                  ),
                  const SizedBox(height: 8),
                  showTime(
                        timetable.firstWhere(
                          (t) =>
                              t["stop_name"] == busDestinationSelections[busId] &&
                              t["bus_id"].toString() ==
                                  busId.toString(),
                          orElse: () => <String, dynamic>{},
                        ),
                        Colors.green,
                      ) ??
                      const SizedBox(),
                  const SizedBox(height: 20),

                  /// SELECT DATE
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      selectedBus == bus && selectedDate != null
                          ? DateFormat("dd MMM yyyy").format(selectedDate!)
                          : l10n.translate("select_travel_date"),
                    ),
                    onPressed: () {
                      setState(() => selectedBus = bus);
                      pickDate();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  /// PAYMENT BUTTONS
                  if (selectedBus == bus)
                    Column(
                      children: [
                        if ((busFares[busId] ?? 0) > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              "${l10n.translate("fare_per_ticket_label")}: ₹${(busFares[busId] ?? 0).toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            payButton(
                              "${l10n.translate("wallet")} (₹${walletBalance.toStringAsFixed(2)})",
                              Colors.deepOrange,
                              () => askTicketCount(bus, "Wallet"),
                            ),
                            const SizedBox(width: 8),
                            payButton(
                              l10n.translate("upi"),
                              Colors.green,
                              () => askTicketCount(bus, "UPI"),
                            ),
                            const SizedBox(width: 8),
                            payButton(
                              l10n.translate("qr"),
                              Colors.blue,
                              () => askTicketCount(bus, "QR"),
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget dropdown(List stops, String? value, Function(String?) onChange, int busId) {
    final l10n = AppLocalization.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: ValueKey<int>(busId), // Unique key for each dropdown
          value: value,
          hint: Text(l10n.translate("select")),
          isExpanded: true,
          items: stops.map<DropdownMenuItem<String>>((s) {
            return DropdownMenuItem(
              value: s["stop_name"],
              child: Text(s["stop_name"]),
            );
          }).toList(),
          onChanged: onChange,
        ),
      ),
    );
  }

  Widget? showTime(Map data, Color color) {
    if (data.isEmpty) return null;

    return Row(
      children: [
        Icon(Icons.access_time, color: color, size: 18),
        const SizedBox(width: 6),
        Text(
          data["time"] ?? "",
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }

  Widget payButton(String text, Color color, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(text, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}