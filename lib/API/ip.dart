import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/login.dart';
import 'package:flutter/material.dart';

class IpScreen extends StatefulWidget {
  @override
  _IpScreenState createState() => _IpScreenState();
}

class _IpScreenState extends State<IpScreen> {
  final TextEditingController ipController = TextEditingController();

  void setBaseUrl() {
    String ip = ipController.text.trim();

    if (ip.isNotEmpty) {
      setState(() {
        baseurl = "http://$ip";
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Base URL: $baseurl")));
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
      // You can use baseUrl directly or pass to next screen
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Enter valid IP")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF3E0), // light orange
      appBar: AppBar(title: Text("Set IP"), backgroundColor: Colors.orange),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: ipController,
              decoration: InputDecoration(
                hintText: "Enter IP Address",
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.orange),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.orange, width: 2),
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: setBaseUrl,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("Set Base URL"),
            ),
          ],
        ),
      ),
    );
  }
}
