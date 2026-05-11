import 'package:busbeenew/API/registerAPI.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class DriverRouteScreen extends StatefulWidget {
  const DriverRouteScreen({super.key});

  @override
  State<DriverRouteScreen> createState() => _DriverRouteScreenState();
}

class _DriverRouteScreenState extends State<DriverRouteScreen> {
  final Dio dio = Dio();
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, dynamic>? _routeData;

  @override
  void initState() {
    super.initState();
    _fetchAssignedRoute();
  }

  Future<void> _fetchAssignedRoute() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final response = await dio.get(
        '$baseurl/allstops/$Busid', // Replace with your API
        // queryParameters: {'driver_id': DRIVER_ID}, // optional
      );
      print(response.data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          _routeData = response.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to fetch route data';
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Route'),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchAssignedRoute,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _buildRouteView(),
    );
  }

  Widget _buildRouteView() {
    final bus = _routeData?['bus'] ?? {};
    final route = _routeData?['route'] ?? {};
    final stops = _routeData?['stops'] as List<dynamic>? ?? [];

    final busName = bus['bus_name'] ?? 'N/A';
    final busNo = bus['bus_no'] ?? 'N/A';
    final routeName =
        '${route['source'] ?? 'N/A'} → ${route['destination'] ?? 'N/A'}';
    final routeTime =
        '${route['start_time'] ?? ''} - ${route['end_time'] ?? ''}';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard('Bus', '$busName ($busNo)', Icons.directions_bus),
          const SizedBox(height: 12),
          _buildInfoCard('Route', '$routeName\n$routeTime', Icons.map),
          const SizedBox(height: 24),
          const Text(
            'Bus Stops',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: stops.isEmpty
                ? const Center(
                    child: Text(
                      'No stops assigned yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: stops.length,
                    itemBuilder: (context, index) {
                      final stop = stops[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(stop['name'] ?? 'N/A'),
                          subtitle: Text(
                            stop['time'] != null
                                ? 'Arrival: ${stop['time']}'
                                : '',
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
