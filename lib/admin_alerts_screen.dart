import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Dio _dio = Dio();
  List<dynamic> _alerts = [];
  Set<String> _acknowledgedIds = {};
  bool _isLoading = true;
  bool _isSoundPlaying = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadAcknowledgedIds().then((_) {
      _fetchAlerts();
    });
    // Refresh alerts every 15 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _fetchAlerts(isAutoRefresh: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadAcknowledgedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? ids = prefs.getStringList('acknowledged_alert_ids');
    if (ids != null) {
      setState(() {
        _acknowledgedIds = ids.toSet();
      });
    }
  }

  Future<void> _saveAcknowledgedIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('acknowledged_alert_ids', _acknowledgedIds.toList());
  }

  Future<void> _fetchAlerts({bool isAutoRefresh = false}) async {
    if (!isAutoRefresh) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      print('🚀 Fetching admin alerts from: $baseurl/api/admin-alerts/');
      final response = await _dio.get('$baseurl/api/admin-alerts/');
      print('✅ Response Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> allAlerts = response.data['alerts'];
        
        // Filter out already acknowledged alerts
        final newVisibleAlerts = allAlerts.where((a) => !_acknowledgedIds.contains(a['id'].toString())).toList();
        
        // If there are new visible alerts that we didn't have before, play sound
        if (newVisibleAlerts.isNotEmpty && newVisibleAlerts.length > _alerts.length) {
          _playSound();
        }

        setState(() {
          _alerts = newVisibleAlerts;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching alerts: $e');
      if (!isAutoRefresh) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _playSound() async {
    if (_isSoundPlaying) return;
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('freesound_community-siren-alert-96052.mp3'));
      setState(() {
        _isSoundPlaying = true;
      });
    } catch (e) {
      print('Error playing sound: $e');
    }
  }

  void _stopSoundAndAcknowledge() {
    _audioPlayer.stop();
    setState(() {
      _isSoundPlaying = false;
      // Acknowledge all currently visible alerts when stopping the sound
      for (var alert in _alerts) {
        _acknowledgedIds.add(alert['id'].toString());
      }
      _alerts = []; // Clear visible alerts as they are now acknowledged
    });
    _saveAcknowledgedIds();
  }

  void _acknowledgeSingle(String id) {
    setState(() {
      _acknowledgedIds.add(id);
      _alerts.removeWhere((a) => a['id'].toString() == id);
      if (_alerts.isEmpty && _isSoundPlaying) {
        _audioPlayer.stop();
        _isSoundPlaying = false;
      }
    });
    _saveAcknowledgedIds();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    const primaryColor = Color(0xFFF07B11);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate("admin_alerts")),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          if (_isSoundPlaying)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.redAccent.withOpacity(0.1),
              child: Column(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    l10n.translate("system_notification"),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _stopSoundAndAcknowledge,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.translate("ok")),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: primaryColor))
                : _alerts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              l10n.translate("caught_up"),
                              style: TextStyle(color: Colors.grey[600], fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchAlerts,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _alerts.length,
                          itemBuilder: (context, index) {
                            final alert = _alerts[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.info_outline, color: primaryColor, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          alert['bus'] ?? 'System',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: primaryColor,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          alert['bus_no'] ?? '',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 24),
                                    Text(
                                      alert['alert'] ?? '',
                                      style: const TextStyle(fontSize: 16, height: 1.4),
                                    ),
                                    const SizedBox(height: 16),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => _acknowledgeSingle(alert['id'].toString()),
                                        child: Text(l10n.translate("ok")),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
