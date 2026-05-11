
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/BUS%20driver/home.dart';
import 'package:busbeenew/conductor/conductorhome.dart';
import 'package:busbeenew/home.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

Future<void> login(
  String username,
  String password,
  BuildContext context,
) async {
  try {
    Response res = await dio.post(
      '$baseurl/LoginPageAPI',
      data: {'Username': username, 'Password': password},
    );

    print(res.data);

    if (res.statusCode == 200 || res.statusCode == 201) {
      // ✅ Correct keys
      LID = res.data['login_id'];
      Busid = res.data['bus_id'];
      String role = res.data['usertype'];

      Widget homeScreen;

      // ✅ Normalize role (important)
      switch (role.toUpperCase()) {
        case 'DRIVER':
          homeScreen = const DriverHomePage();
          break;

        case 'CONDUCTOR':
          homeScreen = const ConductorHomeScreen();
          break;

        default:
          homeScreen = const PassengerHomePage();
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => homeScreen),
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login successful')));
    } else {
      _showError(context, "Login failed");
    }
  } catch (e) {
    print(e);
    _showError(context, "Invalid username or password");
  }
}

void _showError(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}
