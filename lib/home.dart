
import 'package:busbeenew/Ticketbookinghistory.dart';
import 'package:busbeenew/alertscreen.dart';
import 'package:busbeenew/bookticket.dart';
import 'package:busbeenew/complaint.dart';
import 'package:busbeenew/crwddetection.dart';
import 'package:busbeenew/fastestroute.dart';
import 'package:busbeenew/feedback.dart';
import 'package:busbeenew/loc.dart';
import 'package:busbeenew/localtime.dart';
import 'package:busbeenew/profile.dart';
import 'package:busbeenew/viewbusstop.dart';
import 'package:busbeenew/walletRecharge.dart';
import 'package:busbeenew/admin_alerts_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const primaryColor = Color(0xFFF07B11);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BuzBee',
      theme: ThemeData(
        primaryColor: primaryColor,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
        ),
      ),
      home: const PassengerHomePage(),
    );
  }
}

class PassengerHomePage extends StatefulWidget {
  const PassengerHomePage({super.key});

  @override
  State<PassengerHomePage> createState() => _PassengerHomePageState();
}

class _PassengerHomePageState extends State<PassengerHomePage> {
  int _selectedIndex = 0;

  // List of screens for bottom navigation
  final List<Widget> _screens = [
    const HomeScreen(),
    WalletScreen(), // Replace 'LID' with your actual user ID
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: MyApp.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: AppLocalization.of(context).translate("home"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet),
            label: AppLocalization.of(context).translate("wallet"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_circle),
            label: AppLocalization.of(context).translate("profile"),
          ),
        ],
      ),
    );
  }
}

// Home Screen Widget (extracted from your original code)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // ---------------------------------------------------------
  // 🚀 Universal Navigation Handler
  // ---------------------------------------------------------
  void _navigateAction(BuildContext context, String title) {
    switch (title) {
      case "Find Busstop":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BusStopsScreen()),
        );
        break;

      case "Book Ticket":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SearchBusStopScreen()),
        );
        break;

      case "Live Timing":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BusNotificationsScreen()),
        );
        break;

      case "Routes":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FastestRouteScreen()),
        );
        break;

      case "Crowd Prediction":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CrowdDetectionScreen()),
        );
        break;

      case "Alerts":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AlertsScreen()),
        );
        break;

      case "Admin Alerts":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminAlertsScreen()),
        );
        break;

      case "Register Complaint":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ComplaintScreen()),
        );
        break;

      case "Feedback & Ratings":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FeedbackScreen()),
        );
        break;

      case "Booking History":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookingHistoryScreen()),
        );
        break;

      default:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EmptyPage(title: title)),
        );
    }
  }

  static const List<String> _searchOptions = [
    "Find Busstop",
    "Book Ticket",
    "Live Timing",
    "Routes",
    "Crowd Prediction",
    "Alerts",
    "Register Complaint",
    "Feedback & Ratings",
    "Booking History",
    "Admin Alerts",
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],

      // ------------------------------------------------------
      // Drawer
      // ------------------------------------------------------
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [MyApp.primaryColor, Colors.orangeAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Text(
                l10n.translate("more_features"),
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),

            // Complaint
            ListTile(
              leading: const Icon(
                Icons.report_problem,
                color: Colors.redAccent,
              ),
              title: Text(l10n.translate("register_complaint")),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ComplaintScreen()),
                );
              },
            ),

            // Feedback
            ListTile(
              leading: const Icon(
                Icons.rate_review,
                color: Colors.orangeAccent,
              ),
              title: Text(l10n.translate("feedback_ratings")),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FeedbackScreen()),
                );
              },
            ),

            // Booking History
            ListTile(
              leading: const Icon(Icons.history, color: Colors.green),
              title: Text(l10n.translate("booking_history")),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingHistoryScreen(),
                  ),
                );
              },
            ),

            // Multilingual
            ListTile(
              leading: const Icon(Icons.language, color: Colors.green),
              title: Text(l10n.translate("multilingual")),
              onTap: () {
                // You could navigate to settings or just show a message
              },
            ),
          ],
        ),
      ),

      // ----------------------------------------------------
      // Body UI
      // ----------------------------------------------------
      body: Column(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [MyApp.primaryColor, Colors.orangeAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 40),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(
                        Icons.menu,
                        color: Colors.white,
                        size: 30,
                      ),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 15),
                      Text(
                        l10n.translate("app_title"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Icon(
                        Icons.directions_bus,
                        color: Colors.white,
                        size: 50,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.translate("tagline"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return _searchOptions.where((String option) {
                          return option.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          );
                        });
                      },
                      onSelected: (String selection) {
                        _navigateAction(context, selection);
                      },
                      fieldViewBuilder: (
                        BuildContext context,
                        TextEditingController textEditingController,
                        FocusNode focusNode,
                        VoidCallback onFieldSubmitted,
                      ) {
                        return TextField(
                          controller: textEditingController,
                          focusNode: focusNode,
                          onSubmitted: (String value) {
                            onFieldSubmitted();
                          },
                          decoration: InputDecoration(
                            hintText: l10n.translate("search_hint"),
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 0,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        );
                      },
                      optionsViewBuilder: (
                        BuildContext context,
                        AutocompleteOnSelected<String> onSelected,
                        Iterable<String> options,
                      ) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 4.0,
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width - 32,
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final String option = options.elementAt(index);
                                  return InkWell(
                                    onTap: () {
                                      onSelected(option);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.search,
                                            size: 20,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            option,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.black87,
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
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      l10n.translate("quick_actions"),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Quick Action Grid
                  GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    crossAxisCount: 3,
                    childAspectRatio: 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildActionCard(
                        context,
                        Icons.directions_bus,
                        l10n.translate("find_busstop"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.confirmation_number,
                        l10n.translate("book_ticket"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.schedule,
                        l10n.translate("live_timing"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.notification_important,
                        l10n.translate("admin_alerts"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.alt_route,
                        l10n.translate("routes"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.people,
                        l10n.translate("crowd_prediction"),
                      ),
                      _buildActionCard(
                        context,
                        Icons.notifications,
                        l10n.translate("alerts"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // 🔶 Action Card Widget
  // ----------------------------------------------------
  Widget _buildActionCard(BuildContext context, IconData icon, String title) {
    return GestureDetector(
      onTap: () {
        // Since we are using translated titles, we need to handle navigation carefully.
        // Better to use the original key or a dedicated navigation method.
        final l10n = AppLocalization.of(context);
        if (title == l10n.translate("find_busstop")) {
          _navigateAction(context, "Find Busstop");
        } else if (title == l10n.translate("book_ticket")) {
          _navigateAction(context, "Book Ticket");
        } else if (title == l10n.translate("live_timing")) {
          _navigateAction(context, "Live Timing");
        } else if (title == l10n.translate("routes")) {
          _navigateAction(context, "Routes");
        } else if (title == l10n.translate("crowd_prediction")) {
          _navigateAction(context, "Crowd Prediction");
        } else if (title == l10n.translate("alerts")) {
          _navigateAction(context, "Alerts");
        } else if (title == l10n.translate("admin_alerts")) {
          _navigateAction(context, "Admin Alerts");
        } else {
          _navigateAction(context, title);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: MyApp.primaryColor),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------
// Empty Page Template
// -------------------------------------------------------
class EmptyPage extends StatelessWidget {
  final String title;
  const EmptyPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text("$title Page", style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}
