import 'dart:async';
import 'package:busbeenew/API/registerAPI.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TripStatusScreen extends StatefulWidget {
  const TripStatusScreen({Key? key}) : super(key: key);

  @override
  State<TripStatusScreen> createState() => _TripStatusScreenState();
}

class _TripStatusScreenState extends State<TripStatusScreen>
    with WidgetsBindingObserver {
  String tripStatus = "NOT_STARTED"; // NOT_STARTED | RUNNING | COMPLETED
  Timer? locationTimer;
  bool loading = false;

  // Keys for shared preferences
  static const String _tripStatusKey = 'trip_status';
  static const String _tripStartTimeKey = 'trip_start_time';

  // ---------------- LIFECYCLE ----------------

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTripStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Don't stop tracking here if trip is running
    // Only stop when explicitly ending the trip
    if (tripStatus != "RUNNING") {
      _stopLocationTracking();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Save state when going to background
      _saveTripStatus();
    } else if (state == AppLifecycleState.resumed) {
      // Resume UI updates if coming back to foreground
      if (mounted) {
        setState(() {});
      }
    } else if (state == AppLifecycleState.detached) {
      // App is closed
      _saveTripStatus();
    }
  }

  // ---------------- PERSISTENCE ----------------

  Future<void> _saveTripStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tripStatusKey, tripStatus);
      if (tripStatus == "RUNNING") {
        // Save start time if trip is running
        await prefs.setString(
          _tripStartTimeKey,
          DateTime.now().toIso8601String(),
        );
      }
    } catch (e) {
      print("Error saving trip status: $e");
    }
  }

  Future<void> _loadTripStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStatus = prefs.getString(_tripStatusKey) ?? "NOT_STARTED";

      print("Loaded trip status: $savedStatus");

      setState(() {
        tripStatus = savedStatus;
      });

      // If trip was running when app was closed, restart location tracking
      if (savedStatus == "RUNNING" && mounted) {
        _startLocationTracking();
        _checkIfTripShouldAutoStop();
      }
    } catch (e) {
      print("Error loading trip status: $e");
    }
  }

  Future<void> _checkIfTripShouldAutoStop() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final startTimeStr = prefs.getString(_tripStartTimeKey);

      if (startTimeStr != null) {
        final startTime = DateTime.parse(startTimeStr);
        final now = DateTime.now();
        final difference = now.difference(startTime);

        // Auto-stop trip if it's been running for more than 24 hours
        if (difference.inHours >= 24) {
          await _autoStopTrip();
        }
      }
    } catch (e) {
      print("Error checking trip duration: $e");
    }
  }

  Future<void> _autoStopTrip() async {
    if (tripStatus != "RUNNING") return;

    print("Auto-stopping trip (24+ hours)");
    await _sendTripData("STOP");
    _stopLocationTracking();

    setState(() {
      tripStatus = "COMPLETED";
    });

    // Clear saved status
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tripStatusKey);
    await prefs.remove(_tripStartTimeKey);

    _showSnack("Trip auto-stopped after 24 hours");
  }

  Future<void> _clearTripStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tripStatusKey);
      await prefs.remove(_tripStartTimeKey);
    } catch (e) {
      print("Error clearing trip status: $e");
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trip Status"),
        backgroundColor: tripStatus == "RUNNING"
            ? Colors.green.shade700
            : Colors.blue.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _navigateBack(),
        ),
        actions: [
          if (tripStatus == "RUNNING")
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showTripInfo(),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _tripStatusCard(),
            const SizedBox(height: 20),
            _locationCard(),
            const SizedBox(height: 20),
            _warningMessage(),
            const Spacer(),
            _statusIndicator(),
            const SizedBox(height: 20),
            _backgroundInfo(),
          ],
        ),
      ),
    );
  }

  Widget _tripStatusCard() {
    return Card(
      elevation: 5,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tripStatus == "RUNNING"
                ? Colors.green.shade100
                : Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.directions_bus,
            color: tripStatus == "RUNNING" ? Colors.green : Colors.grey,
            size: 30,
          ),
        ),
        title: const Text("Trip Status"),
        subtitle: Text(
          tripStatus == "RUNNING"
              ? "Active - Tap STOP to end trip"
              : tripStatus == "COMPLETED"
              ? "Trip completed successfully"
              : "Ready to start new trip",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: tripStatus == "RUNNING"
                ? Colors.green
                : tripStatus == "COMPLETED"
                ? Colors.blue
                : Colors.black,
          ),
        ),
        trailing: SizedBox(
          width: 120,
          child: ElevatedButton(
            onPressed: loading ? null : _handleTripAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: tripStatus == "RUNNING"
                  ? Colors.red
                  : tripStatus == "COMPLETED"
                  ? Colors.grey
                  : Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Text(
              _buttonText(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _locationCard() {
    return Card(
      elevation: 5,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tripStatus == "RUNNING"
                ? Colors.red.shade100
                : Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.location_on,
            color: tripStatus == "RUNNING" ? Colors.red : Colors.grey,
            size: 30,
          ),
        ),
        title: const Text("Live Location"),
        subtitle: Text(
          tripStatus == "RUNNING"
              ? "Tracking active - Updates every 30 seconds"
              : "Location tracking stopped",
        ),
        trailing: tripStatus == "RUNNING"
            ? const Icon(Icons.sync, color: Colors.green)
            : const Icon(Icons.offline_bolt, color: Colors.grey),
      ),
    );
  }

  Widget _warningMessage() {
    if (tripStatus != "RUNNING") return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "IMPORTANT: Only STOP button ends the trip. "
              "Leaving screen keeps trip running.",
              style: TextStyle(
                color: Colors.orange.shade800,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backgroundInfo() {
    if (tripStatus != "RUNNING") return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue.shade700, size: 18),
              const SizedBox(width: 8),
              Text(
                "Trip Information",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "• Location updates continue in background\n"
            "• You can navigate away from this screen\n"
            "• Only 'Stop Trip' button ends the journey\n"
            "• Trip auto-stops after 24 hours",
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade800,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusIndicator() {
    return Column(
      children: [
        Text(
          "Current Trip Status",
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          decoration: BoxDecoration(
            color: tripStatus == "RUNNING"
                ? Colors.green.shade50
                : tripStatus == "COMPLETED"
                ? Colors.blue.shade50
                : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: tripStatus == "RUNNING"
                  ? Colors.green
                  : tripStatus == "COMPLETED"
                  ? Colors.blue
                  : Colors.orange,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            tripStatus,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: tripStatus == "RUNNING"
                  ? Colors.green.shade800
                  : tripStatus == "COMPLETED"
                  ? Colors.blue.shade800
                  : Colors.orange.shade800,
            ),
          ),
        ),
      ],
    );
  }

  String _buttonText() {
    if (tripStatus == "NOT_STARTED") return "Start Trip";
    if (tripStatus == "RUNNING") return "Stop Trip";
    return "Trip Completed";
  }

  void _showTripInfo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Active Trip"),
          content: const Text(
            "Your trip is currently running.\n\n"
            "Location is being tracked every 30 seconds.\n\n"
            "To end the trip, you MUST tap the 'Stop Trip' button.\n\n"
            "Leaving this screen does NOT stop the trip.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // ---------------- NAVIGATION ----------------

  void _navigateBack() {
    if (tripStatus == "RUNNING") {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Trip Continues in Background"),
            content: const Text(
              "Your trip will continue running.\n\n"
              "Location tracking remains active.\n\n"
              "Return to this screen and tap 'Stop Trip' "
              "when you want to end the journey.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  // Save state before leaving
                  _saveTripStatus();
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Navigate back
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  "OK, Continue Trip",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      );
    } else {
      Navigator.pop(context);
    }
  }

  // ---------------- CORE LOGIC ----------------

  Future<void> _handleTripAction() async {
    setState(() => loading = true);

    try {
      if (tripStatus == "NOT_STARTED") {
        await _sendTripData("START");
        setState(() => tripStatus = "RUNNING");
        _saveTripStatus(); // Save the new status
        _startLocationTracking();
      } else if (tripStatus == "RUNNING") {
        await _sendTripData("STOP");
        _stopLocationTracking();
        setState(() => tripStatus = "COMPLETED");
        _clearTripStatus(); // Clear saved status
      }
    } catch (e) {
      _showSnack("Error: ${e.toString()}");
    }

    setState(() => loading = false);
  }

  // ---------------- LOCATION TRACKING ----------------

  void _startLocationTracking() async {
    if (locationTimer != null) {
      locationTimer?.cancel(); // Cancel existing timer if any
    }

    bool allowed = await _checkPermission();
    if (!allowed) return;

    await _sendCurrentLocation();

    locationTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _sendCurrentLocation(),
    );
  }

  void _stopLocationTracking() {
    locationTimer?.cancel();
    locationTimer = null;
  }

  Future<bool> _checkPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _showSnack("Location permission required");
      return false;
    }
    return true;
  }

  Future<void> _sendCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await _sendTripData(
        "RUNNING",
        lat: position.latitude,
        lng: position.longitude,
      );

      print("📍 Location sent: ${position.latitude}, ${position.longitude}");
    } catch (e) {
      print("❌ Location error: $e");
    }
  }

  // ---------------- SINGLE API ----------------

  Future<void> _sendTripData(String status, {double? lat, double? lng}) async {
    try {
      await dio.post(
        '$baseurl/update_bus_location/',
        data: {
          "bus_id": Busid,
          "login_id": LID,
          "status": status,
          "latitude": lat,
          "longitude": lng,
        },
      );
    } catch (e) {
      print("❌ API error: $e");
      if (mounted && status == "STOP") {
        _showSnack("Error stopping trip, but local state updated");
      }
    }
  }

  // ---------------- UTIL ----------------

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.blue.shade700),
    );
  }
}
