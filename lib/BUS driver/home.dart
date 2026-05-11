
import 'package:busbeenew/BUS%20driver/Viewroute.dart';
import 'package:busbeenew/BUS%20driver/tripstatus.dart';
import 'package:busbeenew/login.dart';
import 'package:flutter/material.dart';

class DriverHomePage extends StatelessWidget {
  const DriverHomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Driver Dashboard"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Driver Info
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: const ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  "Driver Name",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Bus / Vehicle No: KL-07-AB-1234"),
              ),
            ),

            const SizedBox(height: 20),

            // Trip Status
            _buildCard(
              icon: Icons.directions_bus,
              iconColor: Colors.green,
              title: "Trip Status",
              subtitle: "Start / End your trip",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TripStatusScreen()),
                );
              },
            ),

            const SizedBox(height: 16),

            // Live Location
            _buildCard(
              icon: Icons.location_on,
              iconColor: Colors.red,
              title: "Live Location",
              subtitle: "Update your current location",
              onTap: () {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //       builder: (_) => const LiveLocationScreen()),
                // );
              },
            ),

            const SizedBox(height: 16),

            // Assigned Route
            _buildCard(
              icon: Icons.map,
              iconColor: Colors.deepPurple,
              title: "Assigned Route",
              subtitle: "View assigned route",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DriverRouteScreen()),
                );
              },
            ),

            const Spacer(),

            // Logout
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
