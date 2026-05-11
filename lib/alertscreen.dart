// import 'package:busbeenew/API/registerAPI.dart';
// import 'package:busbeenew/loc.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:intl/intl.dart';

// class AlertsScreen extends StatefulWidget {
//   const AlertsScreen({super.key});

//   @override
//   State<AlertsScreen> createState() => _AlertsScreenState();
// }

// class _AlertsScreenState extends State<AlertsScreen> {
//   static const primaryColor = Color(0xFFF07B11);
//   final Dio dio = Dio();

//   List<dynamic> alerts = [];
//   bool isLoading = true;
//   bool isRefreshing = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAlerts();
//   }

//   /// ====================== FETCH ALERTS FROM API ======================
//   Future<void> _fetchAlerts() async {
//     setState(() {
//       isLoading = true;
//       isRefreshing = true;
//     });

//     try {
//       // Call your alerts API
//       final response = await dio.get(
//         "$baseurl/alert/",
//         queryParameters: {"user_id": LID},
//       );

//       print("Alerts API Response: ${response.data}");

//       if (response.statusCode == 200) {
//         // Extract alerts from response object
//         final data = response.data;
//         final alertsList = data['alerts'] is List ? data['alerts'] : [];

//         setState(() {
//           alerts = alertsList;
//         });
//       }
//     } catch (e) {
//       print("Error fetching alerts: $e");
//       setState(() {
//         alerts = [];
//       });

//       final l10n = AppLocalization.of(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("${l10n.translate("failed_to_load_alerts")}: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         isLoading = false;
//         isRefreshing = false;
//       });
//     }
//   }

//   /// ====================== FORMAT MINUTES TO TIME ======================
//   String _formatMinutesToTime(int minutes) {
//     if (minutes < 60) {
//       return '$minutes min';
//     } else {
//       final hours = minutes ~/ 60;
//       final remainingMinutes = minutes % 60;
//       if (remainingMinutes == 0) {
//         return '$hours hour${hours > 1 ? 's' : ''}';
//       } else {
//         return '$hours hour${hours > 1 ? 's' : ''} $remainingMinutes min';
//       }
//     }
//   }

//   /// ====================== FORMAT TIME STRING ======================
//   String _formatTimeString(String? timeString) {
//     if (timeString == null) return '--:--';

//     try {
//       final time = DateFormat('HH:mm:ss').parse(timeString);
//       return DateFormat('hh:mm a').format(time);
//     } catch (e) {
//       return timeString;
//     }
//   }

//   /// ====================== GET TIME STATUS COLOR ======================
//   Color _getTimeStatusColor(int minutesLeft) {
//     if (minutesLeft <= 30) return Colors.green;
//     if (minutesLeft <= 60) return Colors.orange;
//     return Colors.blue;
//   }

//   /// ====================== GET TIME STATUS TEXT ======================
//   String _getTimeStatusText(int minutesLeft) {
//     final l10n = AppLocalization.of(context);
//     if (minutesLeft <= 10) return l10n.translate("arriving_soon");
//     if (minutesLeft <= 30) return l10n.translate("on_the_way");
//     if (minutesLeft <= 60) return l10n.translate("coming_up");
//     return l10n.translate("scheduled_status");
//   }

//   /// ====================== CALCULATE JOURNEY PROGRESS ======================
//   double _calculateJourneyProgress(int minutesToSource, int minutesToDest) {
//     // If journey hasn't started yet (bus hasn't reached source)
//     if (minutesToSource <= 0) return 0.0;

//     // If journey is complete (bus has reached destination)
//     if (minutesToDest <= 0) return 1.0;

//     // Total journey time from now to destination
//     final totalTime = minutesToSource + minutesToDest;
//     if (totalTime <= 0) return 0.0;

//     // Progress is how much of the total time has passed
//     // 0 = at source, 1 = at destination
//     final progress = 1.0 - (minutesToDest / totalTime);
//     return progress.clamp(0.0, 1.0);
//   }

//   /// ====================== BUILD ALERT ITEM ======================
//   Widget _buildAlertItem({
//     required IconData icon,
//     required Color iconColor,
//     required String title,
//     required String message,
//     required int minutesLeft,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: _getTimeStatusColor(minutesLeft).withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: _getTimeStatusColor(minutesLeft).withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: iconColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 20, color: iconColor),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         title,
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: iconColor,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: _getTimeStatusColor(minutesLeft),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Text(
//                         _formatMinutesToTime(minutesLeft),
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 10,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   message,
//                   style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// ====================== BUILD SINGLE ALERT CARD ======================
//   Widget _buildSingleAlertCard(Map<String, dynamic> alert) {
//     final l10n = AppLocalization.of(context);
//     final ticketNo = alert['ticket_no']?.toString() ?? 'N/A';
//     final busName = alert['bus']?.toString() ?? 'Unknown Bus';
//     final sourceStop = alert['source_stop']?.toString() ?? 'Unknown Stop';
//     final destStop = alert['destination_stop']?.toString() ?? 'Unknown Stop';
//     final sourceTime = _formatTimeString(alert['source_arrival_time']);
//     final destTime = _formatTimeString(alert['destination_arrival_time']);
//     final minutesToSource = alert['minutes_left_source'] ?? 0;
//     final minutesToDest = alert['minutes_left_destination'] ?? 0;

//     // Check if alerts are active
//     final hasSourceAlert = minutesToSource > 0;
//     final hasDestAlert = minutesToDest > 0;
//     final hasAnyAlert = hasSourceAlert || hasDestAlert;

//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: Colors.blue.withOpacity(0.3), width: 1),
//       ),
//       elevation: 3,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header with Ticket Info
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.confirmation_number,
//                     color: Colors.orange,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${l10n.translate("ticket")} #$ticketNo',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       Text(
//                         busName,
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 if (hasAnyAlert)
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: primaryColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: primaryColor),
//                     ),
//                     child: Text(
//                       hasSourceAlert && hasDestAlert
//                           ? '2 ${l10n.translate("alerts")}'
//                           : '1 ${l10n.translate("alerts")}',
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.bold,
//                         color: primaryColor,
//                       ),
//                     ),
//                   ),
//               ],
//             ),

//             const SizedBox(height: 16),

//             // Route Information
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade50,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Column(
//                 children: [
//                   // Route Line
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Container(
//                             width: 12,
//                             height: 12,
//                             decoration: const BoxDecoration(
//                               color: Colors.blue,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                           Container(
//                             width: 2,
//                             height: 40,
//                             margin: const EdgeInsets.symmetric(vertical: 4),
//                             color: Colors.grey.shade300,
//                           ),
//                           Container(
//                             width: 12,
//                             height: 12,
//                             decoration: const BoxDecoration(
//                               color: Colors.green,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Source
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   sourceStop,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     Icon(
//                                       Icons.access_time,
//                                       size: 12,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       '${l10n.translate("departure")}: $sourceTime',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey.shade600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),

//                             const SizedBox(height: 40), // Space for the line
//                             // Destination
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   destStop,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     Icon(
//                                       Icons.access_time,
//                                       size: 12,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       '${l10n.translate("arrival")}: $destTime',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey.shade600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             // Alerts Section
//             if (hasAnyAlert) ...[
//               const SizedBox(height: 16),
//               Text(
//                 l10n.translate("active_alerts"),
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14,
//                   color: Colors.black87,
//                 ),
//               ),
//               const SizedBox(height: 8),
//             ],

//             // Departure Alert
//             if (hasSourceAlert)
//               _buildAlertItem(
//                 icon: Icons.directions_bus,
//                 iconColor: Colors.blue,
//                 title: l10n.translate("departure_alert"),
//                 message:
//                     alert['alert_source_message']?.toString() ??
//                     'Bus arriving at $sourceStop in ${_formatMinutesToTime(minutesToSource)}',
//                 minutesLeft: minutesToSource,
//               ),

//             // Arrival Alert
//             if (hasDestAlert)
//               _buildAlertItem(
//                 icon: Icons.flag,
//                 iconColor: Colors.green,
//                 title: l10n.translate("arrival_alert"),
//                 message:
//                     alert['alert_destination_message']?.toString() ??
//                     'You will reach $destStop in ${_formatMinutesToTime(minutesToDest)}',
//                 minutesLeft: minutesToDest,
//               ),

//             // Journey Progress Bar (only if journey has started but not completed)
//             // Journey Progress Bar (only if journey has started but not completed)
//             if (minutesToSource > 0 && minutesToDest > 0) ...[
//               const SizedBox(height: 16),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     l10n.translate("journey_progress"),
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                   const SizedBox(height: 8),
//                   Stack(
//                     children: [
//                       Container(
//                         height: 10,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade200,
//                           borderRadius: BorderRadius.circular(5),
//                         ),
//                         child: FractionallySizedBox(
//                           alignment: Alignment.centerLeft,
//                           widthFactor: _calculateJourneyProgress(
//                             minutesToSource,
//                             minutesToDest,
//                           ),
//                           child: Container(
//                             decoration: BoxDecoration(
//                               color: primaryColor,
//                               borderRadius: BorderRadius.circular(5),
//                             ),
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         left:
//                             MediaQuery.of(context).size.width *
//                             _calculateJourneyProgress(
//                               minutesToSource,
//                               minutesToDest,
//                             ) *
//                             0.9,
//                         child: Transform.translate(
//                           offset: const Offset(-10, -5),
//                           child: Container(
//                             width: 20,
//                             height: 20,
//                             decoration: BoxDecoration(
//                               color: primaryColor,
//                               shape: BoxShape.circle,
//                               border: Border.all(color: Colors.white, width: 2),
//                             ),
//                             child: const Icon(
//                               Icons.directions_bus,
//                               size: 10,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         children: [
//                           Text(
//                             _formatMinutesToTime(minutesToSource),
//                             style: TextStyle(
//                               fontSize: 10,
//                               color: minutesToSource <= 30
//                                   ? Colors.red
//                                   : Colors.grey,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           Text(
//                             l10n.translate("to_departure"),
//                             style: const TextStyle(
//                               fontSize: 9,
//                               color: Colors.grey,
//                             ),
//                           ),
//                         ],
//                       ),
//                       Column(
//                         children: [
//                           Text(
//                             _formatMinutesToTime(minutesToDest),
//                             style: TextStyle(
//                               fontSize: 10,
//                               color: minutesToDest <= 30
//                                   ? Colors.green
//                                   : Colors.grey,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           Text(
//                             l10n.translate("to_arrival"),
//                             style: const TextStyle(
//                               fontSize: 9,
//                               color: Colors.grey,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//             // No Active Journey Message
//             if (!hasAnyAlert)
//               Container(
//                 margin: const EdgeInsets.only(top: 16),
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.info, size: 18, color: Colors.grey.shade600),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         l10n.translate("no_active_alerts_msg"),
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalization.of(context);
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text(
//           l10n.translate("bus_alerts"),
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//             fontSize: 20,
//           ),
//         ),
//         centerTitle: true,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [primaryColor, Colors.orangeAccent],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         actions: [
//           if (alerts.isNotEmpty)
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: _fetchAlerts,
//               tooltip: l10n.translate("refresh_label"),
//             ),
//         ],
//       ),
//       body: isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const CircularProgressIndicator(
//                     valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     l10n.translate("loading_alerts"),
//                     style: const TextStyle(fontSize: 16, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             )
//           : alerts.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(
//                     Icons.notifications_off,
//                     size: 80,
//                     color: Colors.grey,
//                   ),
//                   const SizedBox(height: 20),
//                   Text(
//                     l10n.translate("no_alerts"),
//                     style: const TextStyle(
//                       fontSize: 18,
//                       color: Colors.grey,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     l10n.translate("caught_up"),
//                     style: const TextStyle(fontSize: 14, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             )
//           : RefreshIndicator(
//               onRefresh: _fetchAlerts,
//               child: Column(
//                 children: [
//                   // Info Banner
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     margin: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.blue.shade100),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.info, color: Colors.blue, size: 20),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 l10n.translate("real_time_bus_alerts"),
//                                 style: const TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.blue,
//                                 ),
//                               ),
//                               Text(
//                                 l10n.translate("alert_banner_desc"),
//                                 style: TextStyle(
//                                   fontSize: 11,
//                                   color: Colors.blue.shade700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Alerts Count
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.confirmation_number,
//                           size: 16,
//                           color: Colors.grey,
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           '${alerts.length} ${alerts.length > 1 ? l10n.translate("active_tickets_count_plural") : l10n.translate("active_tickets_count")}',
//                           style: const TextStyle(color: Colors.grey),
//                         ),
//                         const Spacer(),
//                         if (isRefreshing)
//                           const SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: Colors.blue,
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 8),

//                   // Alerts List
//                   Expanded(
//                     child: ListView.builder(
//                       padding: const EdgeInsets.only(bottom: 16),
//                       itemCount: alerts.length,
//                       itemBuilder: (context, index) {
//                         return _buildSingleAlertCard(alerts[index]);
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }

import 'dart:async';

import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:audioplayers/audioplayers.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final Dio dio = Dio();
  final AudioPlayer audioPlayer = AudioPlayer();

  List<Map<String, dynamic>> alerts = [];
  bool isLoading = true;
  Set<String> alertedTickets = {};
  Timer? _alertCheckTimer;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
    // Check alerts every 30 seconds
    _alertCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkArrivalAlerts();
    });
  }

  @override
  void dispose() {
    _alertCheckTimer?.cancel();
    audioPlayer.dispose();
    super.dispose();
  }

  // Helper function to parse time-only string (HH:mm:ss) to DateTime
  DateTime _parseTimeString(String timeStr) {
    try {
      // Split time string
      final parts = timeStr.split(':');
      if (parts.length < 2) return DateTime.now();
      
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      final second = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
      
      // Get today's date
      final now = DateTime.now();
      
      // Create DateTime with today's date and the parsed time
      return DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
        second,
      );
    } catch (e) {
      print("Error parsing time string '$timeStr': $e");
      return DateTime.now();
    }
  }

  Future<void> _fetchAlerts() async {
    setState(() => isLoading = true);

    try {
      final response = await dio.get(
        "$baseurl/alert/",
        queryParameters: {"user_id": LID},
      );
      
      print("📊 API Response: ${response.data}");
      
      if (response.statusCode == 200) {
        final data = response.data;
        final alertsList = data['alerts'] is List ? data['alerts'] : [];
        
        print("✅ Loaded ${alertsList.length} alerts");
        
        // Parse and display arrival times
        final processedAlerts = alertsList.map<Map<String, dynamic>>((alert) {
          final processed = Map<String, dynamic>.from(alert);
          
          try {
            if (alert['destination_arrival_time'] != null) {
              final timeStr = alert['destination_arrival_time'].toString();
              print("🕒 Parsing arrival time: $timeStr");
              
              // Parse time string to DateTime
              final arrivalTime = _parseTimeString(timeStr);
              print("📅 Parsed DateTime: $arrivalTime");
              
              // Format for display
              processed['arrival_display'] = 
                  '${arrivalTime.hour.toString().padLeft(2, '0')}:${arrivalTime.minute.toString().padLeft(2, '0')}';
              
              // Calculate minutes until arrival
              final now = DateTime.now();
              final minutesToArrival = arrivalTime.difference(now).inMinutes;
              processed['minutes_to_arrival'] = minutesToArrival;
              
              print("🚌 Bus: ${alert['bus']}");
              print("🕒 Arrival at: ${arrivalTime.hour}:${arrivalTime.minute}");
              print("⏱️ Minutes to arrival: $minutesToArrival");
              print("🕰️ Current time: ${now.hour}:${now.minute}");
              
              // Check if should alert now
              if (minutesToArrival > 0 && minutesToArrival <= 5) {
                print("🔔 WILL ALERT IN $minutesToArrival MINUTES!");
              } else if (minutesToArrival <= 0) {
                print("⚠️ Arrival time has passed ($minutesToArrival minutes ago)");
              }
            }
          } catch (e) {
            print("❌ Error parsing time: $e");
          }
          
          return processed;
        }).toList();
        
        setState(() => alerts = processedAlerts);
        _checkArrivalAlerts(); // Check immediately
      }
    } catch (e) {
      print("❌ Error fetching alerts: $e");
      setState(() => alerts = []);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _checkArrivalAlerts() {
    if (alerts.isEmpty) {
      print("ℹ️ No alerts to check");
      return;
    }

    final now = DateTime.now();
    print("\n⏰ === CHECKING ARRIVAL ALERTS ===");
    print("🕰️ Current time: ${now.hour}:${now.minute}:${now.second}");

    for (final alert in alerts) {
      final ticketNo = alert['ticket_no']?.toString();
      if (ticketNo == null) continue;

      try {
        final arrivalTimeStr = alert['destination_arrival_time'];
        if (arrivalTimeStr == null) continue;

        print("🎫 Checking ticket #$ticketNo");
        print("🕒 Raw arrival time from API: $arrivalTimeStr");
        
        // Parse the time string
        final arrivalTime = _parseTimeString(arrivalTimeStr.toString());
        final minutesToArrival = arrivalTime.difference(now).inMinutes;

        print("📅 Parsed arrival time: ${arrivalTime.hour}:${arrivalTime.minute}");
        print("⏱️ Minutes to arrival: $minutesToArrival");

        // 🚨 ALERT CONDITION: 5 MINUTES BEFORE ARRIVAL
        if (minutesToArrival > 0 && minutesToArrival <= 5) {
          final alertKey = '${ticketNo}_arrival_${arrivalTime.minute}';
          
          if (!alertedTickets.contains(alertKey)) {
            print("🔔🚨🚨🚨 ALERT! Bus arriving in $minutesToArrival minutes!");
            _triggerArrivalAlert(alert, minutesToArrival, alertKey);
          } else {
            print("✅ Alert already triggered for this ticket");
          }
        } else {
          if (minutesToArrival > 5) {
            print("ℹ️ Arrival in $minutesToArrival minutes (waiting for ≤5)");
          } else if (minutesToArrival <= 0) {
            print("ℹ️ Arrival time has passed ($minutesToArrival minutes ago)");
          }
        }
      } catch (e) {
        print("❌ Error checking alert: $e");
      }
    }
    
    print("✅ === ALERT CHECK COMPLETED ===\n");
  }

  Future<void> _triggerArrivalAlert(
    Map<String, dynamic> alert,
    int minutesLeft,
    String alertKey,
  ) async {
    print("🚨 === TRIGGERING ARRIVAL ALERT ===");
    print("🎫 Ticket: ${alert['ticket_no']}");
    print("🚌 Bus: ${alert['bus']}");
    print("📍 Destination: ${alert['destination_stop']}");
    print("⏱️ Minutes left: $minutesLeft");
    
    // Mark as alerted
    setState(() {
      alertedTickets.add(alertKey);
      print("✅ Added to alerted tickets: $alertKey");
    });

    // Play sound
    print("🔊 Playing alert sound...");
    await _playAlertSound();

    // Show alert dialog
    if (mounted) {
      print("📱 Showing arrival alert dialog");
      _showArrivalAlert(alert, minutesLeft);
    } else {
      print("⚠️ Widget not mounted, cannot show dialog");
    }
    
    print("✅ === ALERT TRIGGERED ===\n");
  }

  Future<void> _playAlertSound() async {
    print("🔊 Attempting to play alert sound...");
    
    try {
      // First try your WhatsApp audio file
      print("📁 Trying WhatsApp audio file...");
      await audioPlayer.play(AssetSource('freesound_community-siren-alert-96052.mp3'));
      print("✅ WhatsApp audio playback started");
    } catch (e) {
      print("❌ Error with WhatsApp audio: $e");
      
      try {
        // Fallback to system sound
        print("🔔 Trying system beep...");
        await audioPlayer.play(DeviceFileSource('/system/media/audio/ui/Effect_Tick.ogg'));
        print("✅ System beep playback started");
      } catch (e2) {
        print("❌ Error with system sound: $e2");
        
        try {
          // Last resort - online sound
          print("🌐 Trying online sound...");
          await audioPlayer.play(UrlSource(
            'https://assets.mixkit.co/sfx/preview/mixkit-alarm-digital-clock-beep-989.mp3'
          ));
          print("✅ Online sound playback started");
        } catch (e3) {
          print("❌ All sound methods failed: $e3");
        }
      }
    }
  }

  void _showArrivalAlert(Map<String, dynamic> alert, int minutesLeft) {
    final busName = alert['bus']?.toString() ?? 'Your bus';
    final stopName = alert['destination_stop']?.toString() ?? 'your destination';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.green[50],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.green, width: 2),
        ),
        title: const Row(
          children: [
            Icon(Icons.directions_bus, color: Colors.green),
            SizedBox(width: 10),
            Text(
              'Bus Departuring!',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$busName is arriving at $stopName'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.access_time, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    'In $minutesLeft minute${minutesLeft > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              print("✅ User acknowledged alert");
              Navigator.pop(context);
              audioPlayer.stop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).then((value) {
      print("📱 Alert dialog closed");
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.translate("bus_alerts"),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              print("🔄 Manual refresh requested");
              _fetchAlerts();
            },
            tooltip: 'Refresh alerts',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : alerts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.notifications_off, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    l10n.translate("no_alerts"),
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : _buildAlertsList(),
    );
  }

  Widget _buildAlertsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return _buildAlertCard(alert);
      },
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final busName = alert['bus']?.toString() ?? 'Unknown Bus';
    final sourceStop = alert['source_stop']?.toString() ?? 'Unknown';
    final destStop = alert['destination_stop']?.toString() ?? 'Unknown';
    final ticketNo = alert['ticket_no']?.toString() ?? 'N/A';
    final arrivalTime = alert['arrival_display'] ?? '--:--';
    final minutesToArrival = alert['minutes_to_arrival'] ?? 0;
    
    final hasArrivalAlert = alertedTickets.any((key) => key.startsWith('${ticketNo}_arrival'));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.directions_bus, color: Colors.blue, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        busName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ticket #$ticketNo',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasArrivalAlert)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green, width: 1),
                    ),
                    child: const Text(
                      'ALERTED',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Route Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  // Source
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          sourceStop,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                  ),

                  // Destination
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'To',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          destStop,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Arrival Time Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getArrivalColor(minutesToArrival).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getArrivalColor(minutesToArrival).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: _getArrivalColor(minutesToArrival),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Arrival Time',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          arrivalTime,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getArrivalColor(minutesToArrival),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getArrivalColor(minutesToArrival),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$minutesToArrival min',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Alert Status Message
            if (minutesToArrival > 0 && minutesToArrival <= 30)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      minutesToArrival <= 5 ? Icons.warning : Icons.notifications,
                      size: 14,
                      color: minutesToArrival <= 5 ? Colors.red : Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        minutesToArrival <= 5
                            ? 'Sound alert will play when bus is 5 minutes away'
                            : 'Arriving in $minutesToArrival minutes',
                        style: TextStyle(
                          fontSize: 11,
                          color: minutesToArrival <= 5 ? Colors.red : Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getArrivalColor(int minutes) {
    if (minutes <= 5) return Colors.red;
    if (minutes <= 15) return Colors.orange;
    if (minutes <= 30) return Colors.blue;
    return Colors.green;
  }
}