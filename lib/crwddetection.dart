
import 'package:busbeenew/API/busstopAPI.dart';
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

class CrowdDetectionScreen extends StatefulWidget {
  const CrowdDetectionScreen({super.key});

  @override
  State<CrowdDetectionScreen> createState() => _CrowdDetectionScreenState();
}

class _CrowdDetectionScreenState extends State<CrowdDetectionScreen> {
  static const primaryColor = Color(0xFFF07B11);
  final Dio dio = Dio();

  // Step 1: Bus Stop Selection
  List<dynamic> busStops = [];
  String? selectedStopId;
  String? selectedStopName;
  String? selectedStopLandmark;
  bool isLoadingStops = true;
  String searchQuery = "";

  // Step 2: Bus Crowd Data
  List<dynamic> busesForSelectedStop = [];
  bool isLoadingBuses = false;

  @override
  void initState() {
    super.initState();
    _fetchBusStops();
  }

  /// ====================== FETCH BUS STOPS ======================
  Future<void> _fetchBusStops() async {
    setState(() {
      isLoadingStops = true;
    });

    try {
      final stops = await fetchbustop();
      setState(() {
        busStops = stops;
      });
    } catch (e) {
      print("Error fetching bus stops: $e");
      final l10n = AppLocalization.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${l10n.translate("failed_to_load_bus_stops")}: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoadingStops = false;
      });
    }
  }

  Future<void> _fetchBusesForStop(
    String stopId,
    String stopName,
    String landmark,
  ) async {
    setState(() {
      isLoadingBuses = true;
      selectedStopId = stopId;
      selectedStopName = stopName;
      selectedStopLandmark = landmark;
      busesForSelectedStop = [];
    });

    try {
      final response = await dio.get("$baseurl/BusTimingAPI/$stopId");
      print("Buses for stop $stopId: ${response.data}");

      if (response.statusCode == 200 && response.data is List) {
        setState(() {
          busesForSelectedStop = response.data;
          // Sort by time
          busesForSelectedStop.sort((a, b) {
            try {
              final timeA = DateFormat('HH:mm').parse(a['Time'] ?? '23:59');
              final timeB = DateFormat('HH:mm').parse(b['Time'] ?? '23:59');
              return timeA.compareTo(timeB);
            } catch (e) {
              return 0;
            }
          });
        });
      }
    } catch (e) {
      print("Error fetching buses for stop: $e");
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text("Failed to load buses: $e"),
      //     backgroundColor: Colors.red,
      //   ),
      // );
    } finally {
      setState(() {
        isLoadingBuses = false;
      });
    }
  }

  /// ====================== GET CROWD STATUS COLOR ======================
  Color _getCrowdStatusColor(String? status) {
    if (status == null) return Colors.grey;

    final statusLower = status.toLowerCase();

    if (statusLower.contains('overcrowded')) return Colors.red.shade700;
    if (statusLower.contains('high')) return Colors.red;
    if (statusLower.contains('moderate') || statusLower.contains('medium')) {
      return Colors.orange;
    }
    if (statusLower.contains('low')) return Colors.green;

    return Colors.grey;
  }

  /// ====================== GET CROWD STATUS ICON ======================
  IconData _getCrowdStatusIcon(String? status) {
    if (status == null) return Icons.help_outline;

    final statusLower = status.toLowerCase();

    if (statusLower.contains('overcrowded')) return Icons.warning;
    if (statusLower.contains('high')) return Icons.people_alt;
    if (statusLower.contains('moderate') || statusLower.contains('medium')) {
      return Icons.people;
    }
    if (statusLower.contains('low')) return Icons.people_outline;

    return Icons.help_outline;
  }

  /// ====================== GET CROWD STATUS DESCRIPTION ======================
  String _getCrowdStatusDescription(String? status) {
    final l10n = AppLocalization.of(context);
    if (status == null) return l10n.translate("unknown_crowd_level");

    final statusLower = status.toLowerCase();

    if (statusLower.contains('overcrowded')) {
      return l10n.translate("overcrowded_msg");
    }
    if (statusLower.contains('high')) return l10n.translate("high_msg");
    if (statusLower.contains('moderate') || statusLower.contains('medium')) {
      return l10n.translate("moderate_msg");
    }
    if (statusLower.contains('low')) return l10n.translate("low_msg");

    return l10n.translate("crowd_information");
  }

  /// ====================== GET LOCALIZED STATUS ======================
  String _getLocalizedCrowdStatus(String status) {
    final l10n = AppLocalization.of(context);
    final statusLower = status.toLowerCase();
    if (statusLower.contains('overcrowded'))
      return l10n.translate("overcrowded_status");
    if (statusLower.contains('high')) return l10n.translate("high_status");
    if (statusLower.contains('moderate') || statusLower.contains('medium'))
      return l10n.translate("moderate_status");
    if (statusLower.contains('low')) return l10n.translate("low_status");
    return status;
  }

  /// ====================== FORMAT TIME ======================
  String _formatTime(String? time) {
    if (time == null) return '--:--';

    try {
      final date = DateFormat('HH:mm').parse(time);
      return DateFormat('hh:mm a').format(date);
    } catch (e) {
      return time;
    }
  }

  /// ====================== GET TIME STATUS ======================
  String _getTimeStatus(String? time) {
    final l10n = AppLocalization.of(context);
    if (time == null) return l10n.translate("unknown_crowd_level");

    try {
      final now = DateTime.now();
      final timing = DateFormat('HH:mm').parse(time);
      final timingDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        timing.hour,
        timing.minute,
      );

      final difference = timingDateTime.difference(now);

      if (difference.inMinutes <= 0) {
        return l10n.translate("departed_status");
      } else if (difference.inMinutes <= 10) {
        return l10n.translate("arriving_soon_status");
      } else if (difference.inMinutes <= 30) {
        return "${l10n.translate("in_min_status")} ${difference.inMinutes} min";
      } else {
        return l10n.translate("scheduled_status");
      }
    } catch (e) {
      return l10n.translate("scheduled_status");
    }
  }

  Color _getTimeStatusColor(String? time) {
    if (time == null) return Colors.grey;

    try {
      final now = DateTime.now();
      final timing = DateFormat('HH:mm').parse(time);
      final timingDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        timing.hour,
        timing.minute,
      );

      final difference = timingDateTime.difference(now);

      if (difference.inMinutes <= 0) {
        return Colors.red;
      } else if (difference.inMinutes <= 30) {
        return Colors.green;
      } else {
        return Colors.blue;
      }
    } catch (e) {
      return Colors.grey;
    }
  }

  List<dynamic> get filteredStops {
    if (searchQuery.isEmpty) return busStops;

    final query = searchQuery.toLowerCase();
    return busStops.where((stop) {
      final name = stop['Stop_name']?.toString().toLowerCase() ?? '';
      final landmark = stop['Landmark']?.toString().toLowerCase() ?? '';
      return name.contains(query) || landmark.contains(query);
    }).toList();
  }

  Widget _buildBusStopCard(dynamic stop) {
    final stopId = stop['id']?.toString() ?? '';
    final name = stop['Stop_name']?.toString() ?? 'Unknown Stop';
    final landmark = stop['Landmark']?.toString() ?? 'No Landmark';
    final photo = stop['Photo']?.toString() ?? '';
    final isSelected = selectedStopId == stopId;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? primaryColor : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      elevation: isSelected ? 3 : 1,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: photo.isNotEmpty
              ? Image.network(
                  baseurl + photo,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.location_on, color: Colors.grey),
                  ),
                )
              : Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          landmark,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          _fetchBusesForStop(stopId, name, landmark);
        },
      ),
    );
  }

  /// ====================== BUILD BUS CARD (Step 2) ======================
  Widget _buildBusCard(Map<String, dynamic> bus, int index) {
    final l10n = AppLocalization.of(context);
    final busName = bus['BusName']?.toString() ?? 'Unknown Bus';
    final time = bus['Time']?.toString() ?? '--:--';
    final status = bus['status']?.toString() ?? 'Unknown';
    final statusColor = _getCrowdStatusColor(status);
    final isCritical =
        status.toLowerCase().contains('overcrowded') ||
        status.toLowerCase().contains('high');

    return Card(
      margin: EdgeInsets.only(
        top: index == 0 ? 0 : 8,
        left: 16,
        right: 16,
        bottom: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: statusColor.withOpacity(isCritical ? 0.5 : 0.3),
          width: isCritical ? 2 : 1,
        ),
      ),
      elevation: isCritical ? 4 : 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bus Header
            Row(
              children: [
                // Bus Icon with Status
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Icon(
                      _getCrowdStatusIcon(status),
                      color: statusColor,
                      size: 28,
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Bus Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        busName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: _getTimeStatusColor(time),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(time),
                            style: TextStyle(
                              fontSize: 14,
                              color: _getTimeStatusColor(time),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Crowd Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    _getLocalizedCrowdStatus(status).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Details Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getTimeStatus(time),
                        style: TextStyle(
                          fontSize: 13,
                          color: _getTimeStatusColor(time),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.translate("arrival_status_label"),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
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
                        _getCrowdStatusDescription(status),
                        style: TextStyle(
                          fontSize: 12,
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.translate("crowd_level_label"),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Crowd Level Indicator
            Container(
              margin: const EdgeInsets.only(top: 12),
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Row(
                children: [
                  // Low indicator
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: status.toLowerCase().contains('low')
                            ? Colors.green
                            : Colors.grey.shade300,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(3),
                          bottomLeft: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),

                  // Medium indicator
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            status.toLowerCase().contains('moderate') ||
                                status.toLowerCase().contains('medium')
                            ? Colors.orange
                            : Colors.grey.shade300,
                      ),
                    ),
                  ),

                  // High indicator
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: status.toLowerCase().contains('high')
                            ? Colors.red
                            : Colors.grey.shade300,
                      ),
                    ),
                  ),

                  // Overcrowded indicator
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: status.toLowerCase().contains('overcrowded')
                            ? Colors.red.shade700
                            : Colors.grey.shade300,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(3),
                          bottomRight: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isCritical)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, size: 16, color: statusColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status.toLowerCase().contains('overcrowded')
                            ? l10n.translate("extremely_crowded_warning")
                            : l10n.translate("highly_crowded_warning"),
                        style: TextStyle(
                          fontSize: 12,
                          color: statusColor,
                          fontWeight: FontWeight.w500,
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

  /// ====================== BUILD CROWD SUMMARY ======================
  Widget _buildCrowdSummary() {
    final l10n = AppLocalization.of(context);
    int overcrowded = 0;
    int high = 0;
    int moderate = 0;
    int low = 0;

    for (var bus in busesForSelectedStop) {
      final status = bus['status']?.toString().toLowerCase() ?? '';
      if (status.contains('overcrowded')) {
        overcrowded++;
      } else if (status.contains('high')) {
        high++;
      } else if (status.contains('moderate') || status.contains('medium')) {
        moderate++;
      } else if (status.contains('low')) {
        low++;
      }
    }

    final total = busesForSelectedStop.length;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate("crowd_distribution"),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 8),

          // Summary stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                overcrowded,
                l10n.translate("overcrowded_status"),
                Colors.red.shade700,
              ),
              _buildSummaryItem(
                high,
                l10n.translate("high_status"),
                Colors.red,
              ),
              _buildSummaryItem(
                moderate,
                l10n.translate("moderate_status"),
                Colors.orange,
              ),
              _buildSummaryItem(
                low,
                l10n.translate("low_status"),
                Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Legend
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${l10n.translate("legend_label")}:",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildLegendItem(
                      Colors.green,
                      l10n.translate("low_status"),
                    ),
                    const SizedBox(width: 12),
                    _buildLegendItem(
                      Colors.orange,
                      l10n.translate("moderate_status"),
                    ),
                    const SizedBox(width: 12),
                    _buildLegendItem(Colors.red, l10n.translate("high_status")),
                    const SizedBox(width: 12),
                    _buildLegendItem(
                      Colors.red.shade700,
                      l10n.translate("overcrowded_status"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(int count, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  /// ====================== CLEAR SELECTION ======================
  void _clearSelection() {
    setState(() {
      selectedStopId = null;
      selectedStopName = null;
      selectedStopLandmark = null;
      busesForSelectedStop = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          selectedStopName == null
              ? l10n.translate("select_bus_stop")
              : l10n.translate("bus_crowd_status"),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, Colors.orangeAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: selectedStopId != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _clearSelection,
                tooltip: l10n.translate("back"),
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: selectedStopId != null
                ? () => _fetchBusesForStop(
                    selectedStopId!,
                    selectedStopName!,
                    selectedStopLandmark!,
                  )
                : _fetchBusStops,
            tooltip: l10n.translate("refresh_label"),
          ),
        ],
      ),
      body: isLoadingStops
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.translate("loading_bus_stops"),
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : selectedStopId == null
          ? // Step 1: Select Bus Stop
            Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, color: primaryColor),
                      hintText: l10n.translate("search_bus_stops"),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),

                // Info Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.blue, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.translate("select_stop_for_crowd_status"),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Results Count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${filteredStops.length} ${l10n.translate("bus_stops_found")}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Bus Stops List
                Expanded(
                  child: filteredStops.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off,
                                size: 60,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.translate("no_bus_stops_found"),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                l10n.translate("try_different_search"),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: filteredStops.length,
                          itemBuilder: (context, index) {
                            return _buildBusStopCard(filteredStops[index]);
                          },
                        ),
                ),
              ],
            )
          : // Step 2: Show Buses for Selected Stop
            isLoadingBuses
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.translate("loading_crowd_data"),
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Selected Stop Info
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange.shade50,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedStopName!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              selectedStopLandmark!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _clearSelection,
                        icon: const Icon(Icons.close, color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                // Crowd Summary
                if (busesForSelectedStop.isNotEmpty) _buildCrowdSummary(),

                const SizedBox(height: 8),

                // Buses List Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_bus,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${busesForSelectedStop.length} ${l10n.translate("upcoming_buses_count")}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const Spacer(),
                      Text(
                        l10n.translate("showing_all_crowd_levels"),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Buses List
                Expanded(
                  child: busesForSelectedStop.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.directions_bus_outlined,
                                size: 60,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.translate("no_buses_scheduled"),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                l10n.translate("check_back_later"),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => _fetchBusesForStop(
                            selectedStopId!,
                            selectedStopName!,
                            selectedStopLandmark!,
                          ),
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: busesForSelectedStop.length,
                            itemBuilder: (context, index) {
                              return _buildBusCard(
                                busesForSelectedStop[index],
                                index,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
