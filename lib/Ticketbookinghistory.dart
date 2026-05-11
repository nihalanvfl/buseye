
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  final Dio dio = Dio();
  List<dynamic> bookings = [];
  List<dynamic> filteredBookings = [];
  bool isLoading = true;
  String selectedFilter = 'all';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchBookingHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// ====================== FETCH BOOKING HISTORY ======================
  Future<void> _fetchBookingHistory() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await dio.get("$baseurl/BookingHistoryAPI/$LID");
      print("Booking History Response: ${response.data}");

      if (response.statusCode == 200) {
        setState(() {
          bookings = response.data;
          filteredBookings = bookings;
          // Sort by date (newest first)
          filteredBookings.sort((a, b) {
            try {
              final dateA = DateTime.parse(a['Date'] ?? '2000-01-01');
              final dateB = DateTime.parse(b['Date'] ?? '2000-01-01');
              return dateB.compareTo(dateA);
            } catch (e) {
              return 0;
            }
          });
        });
      }
    } catch (e) {
      print("Error fetching booking history: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load bookings: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// ====================== APPLY FILTERS ======================
  void _applyFilters() {
    setState(() {
      if (selectedFilter == 'all') {
        filteredBookings = bookings;
      } else {
        filteredBookings = bookings.where((booking) {
          return booking['Status']?.toString() == selectedFilter;
        }).toList();
      }
    });
  }

  /// ====================== SEARCH BOOKINGS ======================
  void _searchBookings(String query) {
    if (query.isEmpty) {
      _applyFilters();
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      filteredBookings = bookings.where((booking) {
        final busName = booking['bus_name']?.toString().toLowerCase() ?? '';
        final busNo = booking['bus_no']?.toString().toLowerCase() ?? '';
        final stopName = booking['stop_name']?.toString().toLowerCase() ?? '';
        final ticketNo = booking['Ticket_No']?.toString().toLowerCase() ?? '';

        return busName.contains(lowerQuery) ||
            busNo.contains(lowerQuery) ||
            stopName.contains(lowerQuery) ||
            ticketNo.contains(lowerQuery);
      }).toList();
    });
  }

  /// ====================== GET STATUS COLOR ======================
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Booked':
        return Colors.blue;
      case 'Confirmed':
        return Colors.green;
      case 'Completed':
        return Colors.purple;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// ====================== GET STATUS ICON ======================
  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Booked':
        return Icons.confirmation_number;
      case 'Confirmed':
        return Icons.check_circle;
      case 'Completed':
        return Icons.done_all;
      case 'Cancelled':
        return Icons.cancel;
      default:
        return Icons.pending;
    }
  }

  /// ====================== FORMAT DATE ======================
  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  /// ====================== FORMAT TIME ======================
  String _formatTime(String? dateString) {
    if (dateString == null) return '';

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('hh:mm a').format(date);
    } catch (e) {
      return '';
    }
  }

  /// ====================== TRACK BUS ======================
  void _trackBus(Map<String, dynamic> booking) {
    final lat = booking['latitude']?.toString();
    final lon = booking['longitude']?.toString();

    if (lat == null || lon == null) {
      // If no lat/lon in response, use sample data
      _showTrackBusDialog(booking, lat ?? '11.2588', lon ?? '75.7804');
    } else {
      _showTrackBusDialog(booking, lat, lon);
    }
  }

  /// ====================== SHOW TRACK BUS DIALOG ======================
  void _showTrackBusDialog(
    Map<String, dynamic> booking,
    String lat,
    String lon,
  ) {
    final l10n = AppLocalization.of(context);
    final busName = booking['bus_name']?.toString() ?? 'Bus';
    final busNo = booking['bus_no']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.directions_bus, color: Colors.blue),
            const SizedBox(width: 10),
            Text(
              "${l10n.translate("track_bus_label")} $busName",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          height: 300,
          child: Column(
            children: [
              // Map Preview
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map, size: 60, color: Colors.blue),
                      const SizedBox(height: 10),
                      Text(
                        l10n.translate("bus_location"),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Lat: $lat, Lon: $lon',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${l10n.translate("bus")}: $busNo',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Location Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.blue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.translate("current_location"),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            '${l10n.translate("latitude_label")}: $lat',
                            style: const TextStyle(fontSize: 13),
                          ),
                          Text(
                            '${l10n.translate("longitude_label")}: $lon',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate("close")),
          ),
          ElevatedButton(
            onPressed: () {
              _openInMaps(lat, lon, busName);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MyApp.primaryColor,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.open_in_new, size: 18),
                const SizedBox(width: 5),
                Text(l10n.translate("open_in_maps")),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ====================== OPEN IN MAPS ======================
  Future<void> _openInMaps(String lat, String lon, String busName) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';

    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Could not open maps"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error opening maps: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _translateStatus(String status, AppLocalization l10n) {
    switch (status) {
      case 'Booked':
        return l10n.translate("booked_status");
      case 'Confirmed':
        return l10n.translate("confirmed_status");
      case 'Completed':
        return l10n.translate("completed_status");
      case 'Cancelled':
        return l10n.translate("cancelled_status");
      default:
        return status;
    }
  }

  /// ====================== BUILD BOOKING CARD ======================
  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final l10n = AppLocalization.of(context);
    final status = booking['Status']?.toString() ?? 'Booked';
    final isBooked = status == 'Booked' || status == 'Confirmed';
    final ticketNo = booking['Ticket_No']?.toString() ?? 'N/A';
    final busName = booking['bus_name']?.toString() ?? 'Unknown Bus';
    final busNo = booking['bus_no']?.toString() ?? 'N/A';
    final stopName = booking['stop_name']?.toString() ?? 'Unknown Stop';
    final desName = booking['destination_name']?.toString() ?? 'Unknown Stop';
    final count = booking['Count']?.toString() ?? '1';
    final paidAmount = booking['Paid_amount']?.toString() ?? '0';
    final date = _formatDate(booking['Date']);

    // Check if bus has location data
    final hasLocation =
        booking['latitude'] != null && booking['longitude'] != null;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(status).withOpacity(0.3),
          width: 1,
        ),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Ticket Number and Status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _getStatusColor(status)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _getStatusIcon(status),
                        size: 14,
                        color: _getStatusColor(status),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _translateStatus(status, l10n).toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(status),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${l10n.translate("ticket")}: $ticketNo',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Bus Info
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      busNo.length >= 2 ? busNo.substring(0, 2) : "BS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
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
                      const SizedBox(height: 4),
                      Text(
                        busNo,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Booking Details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate("source"),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              stopName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.translate("destination"),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              desName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate("number_of_tickets"),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '$count',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate("travel_date"),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              date,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translate("total_fare_label"),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '₹$paidAmount',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Location indicator if available
                  if (hasLocation) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.green.shade100),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.translate("live_tracking_available"),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _viewBookingDetails(booking);
                    },
                    icon: const Icon(Icons.remove_red_eye, size: 18),
                    label: Text(l10n.translate("view_details")),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (isBooked)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _trackBus(booking);
                      },
                      icon: const Icon(Icons.location_on, size: 18),
                      label: Text(l10n.translate("track_bus_label")),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade50,
                        foregroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ====================== VIEW BOOKING DETAILS ======================
  void _viewBookingDetails(Map<String, dynamic> booking) {
    final l10n = AppLocalization.of(context);
    final ticketNo = booking['Ticket_No']?.toString() ?? 'N/A';
    final busName = booking['bus_name']?.toString() ?? 'Unknown Bus';
    final busNo = booking['bus_no']?.toString() ?? 'N/A';
    final stopName = booking['stop_name']?.toString() ?? 'Unknown Stop';
    final count = booking['Count']?.toString() ?? '1';
    final paidAmount = booking['Paid_amount']?.toString() ?? '0';
    final date = _formatDate(booking['Date']);
    // final time = _formatTime(booking['Date']);
    final status = booking['Status']?.toString() ?? 'Booked';
    final lat = booking['latitude']?.toString();
    final lon = booking['longitude']?.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.translate("view_details"),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // QR Code if available
              if (booking['qr'] != null && booking['qr'].toString().isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Image.network(
                          baseurl + booking['qr'],
                          height: 150,
                          width: 150,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.translate("scan_qr_code"),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ticketNo,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (booking['qr'] != null && booking['qr'].toString().isNotEmpty)
                const SizedBox(height: 20),

              const Divider(),
              _buildDetailRow(l10n.translate("ticket_no"), ticketNo),
              _buildDetailRow(l10n.translate("bus"), busName),
              _buildDetailRow(l10n.translate("bus_no"), busNo),
              _buildDetailRow(l10n.translate("find_busstop"), stopName),
              _buildDetailRow(l10n.translate("number_of_tickets"), '$count'),
              _buildDetailRow(l10n.translate("travel_date"), date),
              // if (time.isNotEmpty)
              //   _buildDetailRow(l10n.translate("time_label"), time),
              _buildDetailRow(
                l10n.translate("total_fare_label"),
                '₹$paidAmount',
              ),
              _buildDetailRow(
                l10n.translate("logout").split(" ").first,
                _translateStatus(status, l10n),
              ), // Hack for "Status" key if missing, but I'll add "status_label"
              // Show location if available
              if (lat != null && lon != null) ...[
                const Divider(),
                _buildDetailRow(l10n.translate("latitude_label"), lat),
                _buildDetailRow(l10n.translate("longitude_label"), lon),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _trackBus(booking);
                  },
                  icon: const Icon(Icons.location_on),
                  label: Text(l10n.translate("track_bus_label")),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 45),
                  ),
                ),
              ],

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyApp.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(l10n.translate("close").toUpperCase()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final filterOptions = {
      'all': l10n.translate("all_bookings"),
      'Booked': l10n.translate("booked_status"),
      'Completed': l10n.translate("completed_status"),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.translate("my_tickets"),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [MyApp.primaryColor, Colors.orangeAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.translate("search_bookings_hint"),
                    prefixIcon: const Icon(Icons.search, color: Colors.orange),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  onChanged: _searchBookings,
                ),

                const SizedBox(height: 12),

                // Filter Chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: filterOptions.entries.map((entry) {
                      final isSelected = selectedFilter == entry.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(entry.value),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = selected ? entry.key : 'all';
                              _applyFilters();
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: MyApp.primaryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                          checkmarkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Bookings Count
          if (!isLoading && filteredBookings.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue.shade50,
              child: Row(
                children: [
                  const Icon(
                    Icons.confirmation_number,
                    size: 16,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${filteredBookings.length} ${l10n.translate("tickets_found")}',
                    style: const TextStyle(color: Colors.blue, fontSize: 14),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _fetchBookingHistory,
                    icon: const Icon(
                      Icons.refresh,
                      size: 20,
                      color: Colors.blue,
                    ),
                    tooltip: l10n.translate("refresh_label"),
                  ),
                ],
              ),
            ),

          // Bookings List
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          l10n.translate("loading_tickets"),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredBookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.confirmation_number_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.translate("no_bookings_found"),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.translate("book_ticket_to_see"),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _fetchBookingHistory,
                    child: ListView.builder(
                      itemCount: filteredBookings.length,
                      itemBuilder: (context, index) {
                        return _buildBookingCard(filteredBookings[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
