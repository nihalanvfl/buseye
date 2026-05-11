// // import 'package:flutter/material.dart';
// // import 'main.dart';

// // class BusNotificationsScreen extends StatefulWidget {
// //   const BusNotificationsScreen({super.key});

// //   @override
// //   State<BusNotificationsScreen> createState() => _BusNotificationsScreenState();
// // }

// // class _BusNotificationsScreenState extends State<BusNotificationsScreen> {
// //   bool enableLocalTimeNotifications = false;

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text("Notification"),
// //         centerTitle: true,
// //         flexibleSpace: Container(
// //           decoration: BoxDecoration(
// //             gradient: LinearGradient(
// //               colors: [MyApp.primaryColor, Colors.orangeAccent],
// //               begin: Alignment.topLeft,
// //               end: Alignment.bottomRight,
// //             ),
// //           ),
// //         ),
// //       ),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           children: [
// //             Card(
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(16),
// //               ),
// //               elevation: 4,
// //               child: SwitchListTile(
// //                 title: const Text(
// //                   "Enable Local Time Notifications",
// //                   style: TextStyle(fontWeight: FontWeight.bold),
// //                 ),
// //                 subtitle: const Text(
// //                   "All bus alerts will follow your device's local time",
// //                 ),
// //                 value: enableLocalTimeNotifications,
// //                 activeColor: MyApp.primaryColor,
// //                 onChanged: (val) {
// //                   setState(() {
// //                     enableLocalTimeNotifications = val;
// //                   });
// //                 },
// //               ),
// //             ),
// //             const SizedBox(height: 20),
// import 'package:busbeenew/API/registerAPI.dart';
// import 'package:busbeenew/loc.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:intl/intl.dart';

// class BusNotificationsScreen extends StatefulWidget {
//   const BusNotificationsScreen({super.key});

//   @override
//   State<BusNotificationsScreen> createState() => _BusNotificationsScreenState();
// }

// class _BusNotificationsScreenState extends State<BusNotificationsScreen> {
//   final Dio dio = Dio();
//   final TextEditingController _searchController = TextEditingController();

//   List<dynamic> busStops = [];
//   List<dynamic> filteredStops = [];
//   List<dynamic> busTimingsForSelectedStop =
//       []; // All timings for the selected stop

//   bool isLoadingStops = false;
//   bool isLoadingTimings = false;

//   String? selectedStopId;
//   String? selectedStopName;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAllBusStops();
//   }

//   /// ====================== FETCH ALL BUS STOPS ======================
//   Future<void> _fetchAllBusStops() async {
//     setState(() {
//       isLoadingStops = true;
//     });

//     try {
//       final response = await dio.get("$baseurl/ViewbusStopAPI");
//       if (response.statusCode == 200) {
//         setState(() {
//           busStops = response.data;
//           filteredStops = busStops;
//         });
//       }
//     } catch (e) {
//       print("Error fetching bus stops: $e");
//       if (mounted) {
//         final l10n = AppLocalization.of(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("${l10n.translate("failed_to_load_bus_stops")}: $e"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       setState(() {
//         isLoadingStops = false;
//       });
//     }
//   }

//   /// ====================== SEARCH BUS STOPS ======================
//   void _searchStops(String query) {
//     if (query.isEmpty) {
//       setState(() {
//         filteredStops = busStops;
//       });
//       return;
//     }

//     final lowerQuery = query.toLowerCase();
//     setState(() {
//       filteredStops = busStops.where((stop) {
//         final name = stop['Stop_name']?.toString().toLowerCase() ?? '';
//         final landmark = stop['Landmark']?.toString().toLowerCase() ?? '';
//         return name.contains(lowerQuery) || landmark.contains(lowerQuery);
//       }).toList();
//     });
//   }

//   /// ====================== FETCH TIMINGS FOR SELECTED STOP ======================
//   Future<void> _fetchTimingsForStop(String stopId, String stopName) async {
//     setState(() {
//       isLoadingTimings = true;
//       selectedStopId = stopId;
//       selectedStopName = stopName;
//       busTimingsForSelectedStop = [];
//     });

//     try {
//       final response = await dio.get("$baseurl/BusTimingAPI/$stopId");
//       print("Timings response for stop $stopId: ${response.data}");

//       if (response.statusCode == 200 && response.data is List) {
//         setState(() {
//           busTimingsForSelectedStop = response.data;

//           // Sort timings by time
//           busTimingsForSelectedStop.sort((a, b) {
//             try {
//               final timeA = DateFormat('HH:mm').parse(a['Time'] ?? '23:59');
//               final timeB = DateFormat('HH:mm').parse(b['Time'] ?? '23:59');
//               return timeA.compareTo(timeB);
//             } catch (e) {
//               return 0;
//             }
//           });
//         });
//       }
//     } catch (e) {
//       print("Error fetching timings: $e");
//       if (mounted) {
//         final l10n = AppLocalization.of(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("${l10n.translate("no_timings_found")}: $e"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       setState(() {
//         isLoadingTimings = false;
//       });
//     }
//   }

//   /// ====================== BUILD BUS STOP CARD ======================
//   Widget _buildBusStopCard(dynamic stop) {
//     final l10n = AppLocalization.of(context);
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 2,
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 10,
//         ),
//         leading: CircleAvatar(
//           backgroundColor: Colors.orange.shade100,
//           child: const Icon(Icons.directions_bus, color: Colors.orange),
//         ),
//         title: Text(
//           stop['Stop_name']?.toString() ?? l10n.translate("unknown_stop"),
//           style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//         ),
//         subtitle: Text(
//           stop['Landmark']?.toString() ?? l10n.translate("no_landmark"),
//           style: const TextStyle(fontSize: 13, color: Colors.grey),
//         ),
//         trailing: selectedStopId == stop['id']?.toString()
//             ? const Icon(Icons.check_circle, color: Colors.green)
//             : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
//         onTap: () {
//           _fetchTimingsForStop(
//             stop['id']?.toString() ?? '',
//             stop['Stop_name']?.toString() ?? l10n.translate("unknown_stop"),
//           );
//         },
//       ),
//     );
//   }

//   /// ====================== BUILD SCHEDULE TIMELINE CARD ======================
//   Widget _buildScheduleTimelineCard(dynamic timing) {
//     final time = timing['Time'];
//     final busName = timing['BusName'];
//     final busNo = timing['bus_no'];

//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 2,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Time Circle
//             Container(
//               width: 70,
//               height: 70,
//               decoration: BoxDecoration(
//                 color: _getTimeColor(time),
//                 borderRadius: BorderRadius.circular(35),
//                 boxShadow: [
//                   BoxShadow(
//                     color: _getTimeColor(time).withOpacity(0.3),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     _formatTime(time),
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                   Text(
//                     _getTimeStatusShort(time),
//                     style: const TextStyle(color: Colors.white, fontSize: 11),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(width: 16),

//             // Bus Info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           busName ??
//                               AppLocalization.of(
//                                 context,
//                               ).translate("unknown_stop"),
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 16,
//                           ),
//                         ),
//                       ),
//                       if (busNo != null)
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.orange.shade100,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Text(
//                             busNo,
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 12,
//                               color: Colors.orange,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),

//                   const SizedBox(height: 8),

//                   // Status Bar
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: _getTimeColor(time).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(
//                         color: _getTimeColor(time).withOpacity(0.3),
//                         width: 1,
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(
//                           _getTimeIcon(time),
//                           color: _getTimeColor(time),
//                           size: 16,
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Text(
//                             _getTimeStatus(time),
//                             style: TextStyle(
//                               color: _getTimeColor(time),
//                               fontWeight: FontWeight.w600,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Additional Info
//                   if (timing['trip_type'] != null || timing['route'] != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8),
//                       child: Wrap(
//                         spacing: 8,
//                         runSpacing: 4,
//                         children: [
//                           if (timing['trip_type'] != null)
//                             Chip(
//                               label: Text(
//                                 timing['trip_type'],
//                                 style: const TextStyle(fontSize: 11),
//                               ),
//                               backgroundColor: Colors.grey.shade100,
//                               visualDensity: VisualDensity.compact,
//                             ),
//                           if (timing['route'] != null)
//                             Chip(
//                               label: Text(
//                                 '${AppLocalization.of(context).translate("routes")}: ${timing['route']}',
//                                 style: const TextStyle(fontSize: 11),
//                               ),
//                               backgroundColor: Colors.blue.shade50,
//                               visualDensity: VisualDensity.compact,
//                             ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ====================== BUILD SCHEDULE LIST ======================
//   Widget _buildScheduleList() {
//     final l10n = AppLocalization.of(context);
//     if (busTimingsForSelectedStop.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.schedule, size: 60, color: Colors.grey),
//             const SizedBox(height: 16),
//             Text(
//               l10n.translate("no_schedule_available"),
//               style: const TextStyle(fontSize: 16, color: Colors.grey),
//             ),
//             Text(
//               l10n.translate("no_timings_found"),
//               style: const TextStyle(fontSize: 14, color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }

//     return ListView.builder(
//       itemCount: busTimingsForSelectedStop.length,
//       itemBuilder: (context, index) {
//         return _buildScheduleTimelineCard(busTimingsForSelectedStop[index]);
//       },
//     );
//   }

//   /// ====================== BUILD SCHEDULE STATISTICS ======================
//   Widget _buildScheduleStatistics() {
//     if (busTimingsForSelectedStop.isEmpty) return const SizedBox();
//     final l10n = AppLocalization.of(context);

//     final now = DateTime.now();
//     int upcomingCount = 0;
//     int departedCount = 0;
//     String? nextBusTime;

//     for (var timing in busTimingsForSelectedStop) {
//       final time = timing['Time'];
//       if (time != null) {
//         try {
//           final timingDateTime = DateFormat('HH:mm').parse(time);
//           final todayTiming = DateTime(
//             now.year,
//             now.month,
//             now.day,
//             timingDateTime.hour,
//             timingDateTime.minute,
//           );

//           if (todayTiming.isAfter(now)) {
//             upcomingCount++;
//             if (nextBusTime == null) {
//               nextBusTime = _formatTime(time);
//             }
//           } else {
//             departedCount++;
//           }
//         } catch (e) {
//           // Skip invalid times
//         }
//       }
//     }

//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.blue.shade50,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.blue.shade100),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             l10n.translate("schedule_summary"),
//             style: const TextStyle(
//               fontWeight: FontWeight.w600,
//               fontSize: 16,
//               color: Colors.blue,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               _buildStatCard(
//                 l10n.translate("upcoming"),
//                 upcomingCount.toString(),
//                 Colors.green,
//                 Icons.access_time,
//               ),
//               const SizedBox(width: 12),
//               _buildStatCard(
//                 l10n.translate("departed_status"),
//                 departedCount.toString(),
//                 Colors.red,
//                 Icons.done_all,
//               ),
//               const SizedBox(width: 12),
//               _buildStatCard(
//                 l10n.translate("total"),
//                 busTimingsForSelectedStop.length.toString(),
//                 Colors.blue,
//                 Icons.list,
//               ),
//             ],
//           ),
//           if (nextBusTime != null) ...[
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.green.shade50,
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.green.shade100),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.next_plan, color: Colors.green.shade700),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           l10n.translate("next_bus"),
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.green.shade700,
//                           ),
//                         ),
//                         Text(
//                           nextBusTime!,
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildStatCard(
//     String title,
//     String value,
//     Color color,
//     IconData icon,
//   ) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: color.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             Icon(icon, size: 20, color: color),
//             const SizedBox(height: 4),
//             Text(
//               value,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//                 color: color,
//               ),
//             ),
//             Text(title, style: TextStyle(fontSize: 10, color: color)),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ====================== TIME HELPER FUNCTIONS ======================
//   Color _getTimeColor(String? time) {
//     if (time == null) return Colors.grey;

//     try {
//       final now = DateTime.now();
//       final timing = DateFormat('HH:mm').parse(time);
//       final timingDateTime = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         timing.hour,
//         timing.minute,
//       );

//       final difference = timingDateTime.difference(now);

//       if (difference.inMinutes <= 0) {
//         return Colors.red; // Past
//       } else if (difference.inMinutes <= 30) {
//         return Colors.green; // Next 30 mins
//       } else {
//         return Colors.blue; // Future
//       }
//     } catch (e) {
//       return Colors.grey;
//     }
//   }

//   IconData _getTimeIcon(String? time) {
//     if (time == null) return Icons.schedule;

//     try {
//       final now = DateTime.now();
//       final timing = DateFormat('HH:mm').parse(time);
//       final timingDateTime = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         timing.hour,
//         timing.minute,
//       );

//       final difference = timingDateTime.difference(now);

//       if (difference.inMinutes <= 0) {
//         return Icons.done_all; // Past
//       } else if (difference.inMinutes <= 10) {
//         return Icons.notifications_active; // Arriving soon
//       } else if (difference.inMinutes <= 30) {
//         return Icons.access_time; // Next 30 mins
//       } else {
//         return Icons.calendar_today; // Future
//       }
//     } catch (e) {
//       return Icons.schedule;
//     }
//   }

//   String _getTimeStatus(String? time) {
//     if (time == null)
//       return AppLocalization.of(context).translate("unknown_stop");
//     final l10n = AppLocalization.of(context);

//     try {
//       final now = DateTime.now();
//       final timing = DateFormat('HH:mm').parse(time);
//       final timingDateTime = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         timing.hour,
//         timing.minute,
//       );

//       final difference = timingDateTime.difference(now);

//       if (difference.inMinutes <= 0) {
//         return l10n.translate("departed_status");
//       } else if (difference.inMinutes <= 5) {
//         return l10n.translate("arriving_now");
//       } else if (difference.inMinutes <= 10) {
//         return "${l10n.translate("arriving_in")} ${difference.inMinutes} ${l10n.translate("mins_before").replaceAll(" minutes before", "")}";
//       } else if (difference.inMinutes <= 30) {
//         return "${l10n.translate("in_min_status")} ${difference.inMinutes} ${l10n.translate("mins_before").replaceAll(" minutes before", "")}";
//       } else {
//         return l10n.translate("scheduled_status");
//       }
//     } catch (e) {
//       return l10n.translate("scheduled_status");
//     }
//   }

//   String _getTimeStatusShort(String? time) {
//     if (time == null) return '--';
//     final l10n = AppLocalization.of(context);

//     try {
//       final now = DateTime.now();
//       final timing = DateFormat('HH:mm').parse(time);
//       final timingDateTime = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         timing.hour,
//         timing.minute,
//       );

//       final difference = timingDateTime.difference(now);

//       if (difference.inMinutes <= 0) {
//         return l10n.translate("departed_status");
//       } else if (difference.inMinutes <= 30) {
//         return l10n.translate("soon");
//       } else {
//         return l10n.translate("later");
//       }
//     } catch (e) {
//       return '--';
//     }
//   }

//   String _formatTime(String? time) {
//     if (time == null) return '--:--';

//     try {
//       final date = DateFormat('HH:mm').parse(time);
//       return DateFormat('hh:mm a').format(date);
//     } catch (e) {
//       return time;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalization.of(context);
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(l10n.translate("bus_schedule")),
//         centerTitle: true,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFFF07B11), Colors.orangeAccent],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           // Search Bar
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.grey.shade50,
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: l10n.translate("search_bus_stops_hint"),
//                 prefixIcon: const Icon(Icons.search, color: Colors.orange),
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 16,
//                 ),
//               ),
//               onChanged: _searchStops,
//             ),
//           ),

//           // Main Content
//           Expanded(
//             child: isLoadingStops
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             Color(0xFFF07B11),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(l10n.translate("loading_bus_stops")),
//                       ],
//                     ),
//                   )
//                 : _buildMainContent(),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMainContent() {
//     final l10n = AppLocalization.of(context);
//     return Column(
//       children: [
//         // Selected Stop Info
//         if (selectedStopName != null)
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.orange.shade50,
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.orange,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.location_on,
//                     color: Colors.white,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         selectedStopName!,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 18,
//                         ),
//                       ),
//                       Text(
//                         l10n.translate("bus_schedule"),
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey.shade700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () {
//                     setState(() {
//                       selectedStopId = null;
//                       selectedStopName = null;
//                       busTimingsForSelectedStop = [];
//                     });
//                   },
//                   icon: const Icon(Icons.close, color: Colors.grey, size: 24),
//                 ),
//               ],
//             ),
//           ),

//         // Schedule Content
//         if (selectedStopId != null)
//           Expanded(
//             child: isLoadingTimings
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             Color(0xFFF07B11),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(l10n.translate("loading_crowd_data")),
//                       ],
//                     ),
//                   )
//                 : Column(
//                     children: [
//                       // Statistics
//                       _buildScheduleStatistics(),

//                       const SizedBox(height: 8),

//                       // Schedule Header
//                       Padding(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 8,
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.schedule, color: Colors.orange),
//                             const SizedBox(width: 8),
//                             Text(
//                               "${l10n.translate("bus_schedule")} (${busTimingsForSelectedStop.length})",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 16,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       // Schedule List
//                       Expanded(
//                         child: RefreshIndicator(
//                           onRefresh: () => _fetchTimingsForStop(
//                             selectedStopId!,
//                             selectedStopName!,
//                           ),
//                           child: _buildScheduleList(),
//                         ),
//                       ),
//                     ],
//                   ),
//           )
//         else
//           // Bus Stops List
//           Expanded(
//             child: filteredStops.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(
//                           Icons.search_off,
//                           size: 60,
//                           color: Colors.grey,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           l10n.translate("no_bus_stops_found"),
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Colors.grey,
//                           ),
//                         ),
//                         Text(
//                           l10n.translate("try_different_search"),
//                           style: const TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     itemCount: filteredStops.length,
//                     itemBuilder: (context, index) {
//                       return _buildBusStopCard(filteredStops[index]);
//                     },
//                   ),
//           ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';

class BusNotificationsScreen extends StatefulWidget {
  const BusNotificationsScreen({super.key});

  @override
  State<BusNotificationsScreen> createState() =>
      _BusNotificationsScreenState();
}

class _BusNotificationsScreenState extends State<BusNotificationsScreen> {
  final Dio dio = Dio();
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> busStops = [];
  List<dynamic> filteredStops = [];
  List<dynamic> busTimingsForSelectedStop = [];

  bool isLoadingStops = false;
  bool isLoadingTimings = false;

  String? selectedStopId;
  String? selectedStopName;

  @override
  void initState() {
    super.initState();
    _fetchAllBusStops();
  }

  /// ================= FETCH BUS STOPS =================
  Future<void> _fetchAllBusStops() async {
    setState(() => isLoadingStops = true);
    try {
      final response = await dio.get("$baseurl/ViewbusStopAPI");
      if (response.statusCode == 200) {
        busStops = response.data;
        filteredStops = busStops;
      }
    } catch (e) {
      debugPrint("Bus stop error: $e");
    }
    setState(() => isLoadingStops = false);
  }

  /// ================= SEARCH =================
  void _searchStops(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredStops = busStops.where((stop) {
        return stop['Stop_name'].toString().toLowerCase().contains(q) ||
            stop['Landmark'].toString().toLowerCase().contains(q);
      }).toList();
    });
  }

  /// ================= FETCH TIMINGS =================
  Future<void> _fetchTimingsForStop(String id, String name) async {
    setState(() {
      selectedStopId = id;
      selectedStopName = name;
      busTimingsForSelectedStop.clear();
      isLoadingTimings = true;
    });

    try {
      final response = await dio.get("$baseurl/BusTimingAPI/$id");
      if (response.statusCode == 200 && response.data is List) {
        busTimingsForSelectedStop = response.data;

        busTimingsForSelectedStop.sort((a, b) {
          final t1 = DateFormat('HH:mm').parse(a['Time']);
          final t2 = DateFormat('HH:mm').parse(b['Time']);
          return t1.compareTo(t2);
        });
      }
    } catch (e) {
      debugPrint("Timing error: $e");
    }

    setState(() => isLoadingTimings = false);
  }

  /// ================= BOARD UI =================
  Widget _buildBoardSchedule() {
  if (busTimingsForSelectedStop.isEmpty) {
    return const Center(child: Text("No timings available"));
  }

  List<dynamic> left = [];
  List<dynamic> right = [];

  for (int i = 0; i < busTimingsForSelectedStop.length; i++) {
    i.isEven ? left.add(busTimingsForSelectedStop[i]) : right.add(busTimingsForSelectedStop[i]);
  }

  return Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF1E6B3F),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildBoardColumn(left)),
        const SizedBox(width: 24),
        Expanded(child: _buildBoardColumn(right)),
      ],
    ),
  );
}

  Widget _buildBoardColumn(List<dynamic> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: list.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  item['Time'] ?? '--:--',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item['BusName'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// ================= BUS STOP CARD =================
  Widget _buildBusStopCard(dynamic stop) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.directions_bus, color: Colors.orange),
        title: Text(stop['Stop_name']),
        subtitle: Text(stop['Landmark']),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _fetchTimingsForStop(
          stop['id'].toString(),
          stop['Stop_name'],
        ),
      ),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate("bus_schedule")),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF07B11), Colors.orangeAccent],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _searchStops,
              decoration: InputDecoration(
                hintText: "Search bus stops",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// CONTENT
          Expanded(
            child: selectedStopId == null
                ? isLoadingStops
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: filteredStops.length,
                        itemBuilder: (c, i) =>
                            _buildBusStopCard(filteredStops[i]),
                      )
                : isLoadingTimings
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          /// HEADER
                          Container(
                            color: Colors.orange.shade50,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on,
                                    color: Colors.orange),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    selectedStopName!,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    setState(() {
                                      selectedStopId = null;
                                      selectedStopName = null;
                                    });
                                  },
                                )
                              ],
                            ),
                          ),

                          /// BOARD
                          Expanded(child: _buildBoardSchedule()),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
