
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'main.dart';

class FastestRouteScreen extends StatefulWidget {
  const FastestRouteScreen({super.key});

  @override
  State<FastestRouteScreen> createState() => _FastestRouteScreenState();
}

class _FastestRouteScreenState extends State<FastestRouteScreen> {
  final Dio dio = Dio();
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  List<dynamic> routeData = [];
  bool isLoading = false;
  bool hasSearched = false;
  String? shortestDistance;

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  /// ====================== FIND ROUTES ======================
  Future<void> _findRoutes() async {
    final l10n = AppLocalization.of(context);
    final source = _sourceController.text.trim();
    final destination = _destinationController.text.trim();

    if (source.isEmpty || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate("enter_both_source_dest")),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      routeData = [];
      shortestDistance = null;
      hasSearched = true;
    });

    try {
      // Call your API to find routes
      final response = await dio.post(
        "$baseurl/fastestroute/",
        data: {'source': source, 'destination': destination},
      );

      if (response.statusCode == 200 && response.data is List) {
        final routes = List.from(response.data);

        // Find shortest distance
        String? minDist;
        for (var route in routes) {
          final distanceStr = route['distance']?.toString();
          if (distanceStr != null) {
            try {
              final distance = double.tryParse(distanceStr);
              if (distance != null) {
                final formattedDist = distance.toStringAsFixed(1);
                if (minDist == null || distance < double.parse(minDist)) {
                  minDist = formattedDist;
                }
              }
            } catch (e) {
              print("Error parsing distance: $e");
            }
          }
        }

        setState(() {
          routeData = routes;
          shortestDistance = minDist;
        });
      }
    } catch (e) {
      print("Error finding routes: $e");

      // Fallback to sample data if API fails
      _useSampleData();

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text("API error: $e"),
      //     backgroundColor: Colors.orange,
      //   ),
      // );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// ====================== SAMPLE DATA FALLBACK ======================
  void _useSampleData() {
    final sampleRoutes = [
      {
        'source': 'Palayam',
        'destination': 'Mavoor',
        'distance': 17.0,
        'min_charge': null,
      },
      {
        'source': 'Palayam',
        'destination': 'Mavoor',
        'distance': 32.0,
        'min_charge': null,
      },
      {
        'source': 'Palayam',
        'destination': 'Mavoor',
        'distance': 2.0,
        'min_charge': null,
      },
    ];

    // Find shortest distance
    String? minDist;
    for (var route in sampleRoutes) {
      final distance = route['distance'];
      if (distance != null) {
        final distanceStr = distance.toString();
        final formattedDist =
            double.tryParse(distanceStr)?.toStringAsFixed(1) ?? distanceStr;
        if (minDist == null ||
            double.tryParse(formattedDist)! < double.tryParse(minDist)!) {
          minDist = formattedDist;
        }
      }
    }

    setState(() {
      routeData = sampleRoutes;
      shortestDistance = minDist;
    });
  }

  /// ====================== GET DISTANCE STRING ======================
  String _getDistanceString(dynamic distance) {
    if (distance == null) return 'N/A';

    try {
      final distStr = distance.toString();
      final distNum = double.tryParse(distStr);
      if (distNum != null) {
        return distNum.toStringAsFixed(1);
      }
      return distStr;
    } catch (e) {
      return distance.toString();
    }
  }

  /// ====================== IS SHORTEST ROUTE ======================
  bool _isShortestRoute(dynamic distance) {
    if (distance == null || shortestDistance == null) return false;

    try {
      final distStr = distance.toString();
      final distNum = double.tryParse(distStr);
      final shortestNum = double.tryParse(shortestDistance!);

      return distNum != null && shortestNum != null && distNum == shortestNum;
    } catch (e) {
      return false;
    }
  }

  /// ====================== BUILD ROUTE CARD ======================
  Widget _buildRouteCard(Map<String, dynamic> route, int index) {
    final l10n = AppLocalization.of(context);
    final distance = _getDistanceString(route['distance']);
    final isShortest = _isShortestRoute(route['distance']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isShortest ? Colors.green : Colors.grey.shade300,
          width: isShortest ? 2 : 1,
        ),
      ),
      elevation: isShortest ? 3 : 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Route info
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          route['source']?.toString() ?? 'Unknown',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          route['destination']?.toString() ?? 'Unknown',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),

                // Distance
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isShortest
                        ? Colors.green.shade50
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isShortest
                          ? Colors.green.shade200
                          : Colors.blue.shade200,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$distance km',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isShortest ? Colors.green : Colors.blue,
                        ),
                      ),
                      if (isShortest)
                        Text(
                          l10n.translate("shortest_badge"),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            // Additional info
            if (route['min_charge'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.currency_rupee,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.translate("min_charge_label")}: ${route['min_charge']}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.translate("route_distance_finder"),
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
          // Search Section
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                // Source Input
                TextField(
                  controller: _sourceController,
                  decoration: InputDecoration(
                    labelText: l10n.translate("from_source"),
                    hintText: l10n.translate("eg_source"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 15),

                // Destination Input
                TextField(
                  controller: _destinationController,
                  decoration: InputDecoration(
                    labelText: l10n.translate("to_destination"),
                    hintText: l10n.translate("eg_destination"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: Colors.green,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 25),

                // Find Routes Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _findRoutes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyApp.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.translate("find_routes_btn"),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),

          // Shortest Distance Banner
          if (shortestDistance != null)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.green.shade50,
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.green, size: 24),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.translate("shortest_distance_label"),
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "$shortestDistance km",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    "${routeData.length} ${l10n.translate("routes")}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

          // Results Section
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(l10n.translate("finding_routes")),
                      ],
                    ),
                  )
                : hasSearched
                ? routeData.isEmpty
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
                                l10n.translate("no_routes_found"),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: routeData.length,
                          itemBuilder: (context, index) {
                            return _buildRouteCard(routeData[index], index);
                          },
                        )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.route, size: 60, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          l10n.translate("enter_source_dest"),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          l10n.translate("to_find_shortest"),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
