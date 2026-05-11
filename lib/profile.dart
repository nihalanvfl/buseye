
import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/editprofile.dart';import 'package:busbeenew/loc.dart';
import 'package:busbeenew/login.dart';
import 'package:busbeenew/main.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const Color primaryColor = Color(0xFFF07B11);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Dio dio = Dio();

  String name = "";
  String username = "";
  String age = "";
  String contact = "";
  String email = "";
  String? profileImage;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  /// ====================== FETCH PROFILE DATA ======================
  Future<void> _fetchProfileData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await dio.get(
        "$baseurl/ProfileAPI/$LID", // API endpoint for profile
      );

      print("Profile API Response: ${response.data}");

      if (response.statusCode == 200) {
        final data = response.data;

        setState(() {
          name = data['Name']?.toString() ?? "John Doe";
          username = data['username']?.toString() ?? "buzbee_user";
          age = data['Age']?.toString() ?? "25";
          contact = data['Contact_NO']?.toString() ?? "9876543210";
          email = data['Email']?.toString() ?? "john@example.com";
          profileImage = data['profile_image']?.toString();
        });
      }
    } catch (e) {
      print("Error fetching profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load profile: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  /// ====================== UPDATE PROFILE DATA ======================
  Future<bool> _updateProfileData(Map<String, dynamic> updatedData) async {
    try {
      final response = await dio.post(
        "$baseurl/ProfileAPI/$LID",
        data: updatedData,
      );

      if (response.statusCode == 200) {
        // Update local state with new data
        setState(() {
          name = updatedData['name']?.toString() ?? name;
          username = updatedData['username']?.toString() ?? username;
          age = updatedData['age']?.toString() ?? age;
          contact = updatedData['contact']?.toString() ?? contact;
          email = updatedData['email']?.toString() ?? email;
        });

        return true; // Return true for success
      }
      return false; // Return false if status code not 200
    } catch (e) {
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update profile: $e"),
          backgroundColor: Colors.red,
        ),
      );
      return false; // Return false on error
    }
  }

  /// ====================== LOGOUT ======================
  void _logout() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Logged out successfully")));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      ProfileScreen.primaryColor,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Loading profile...",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // 🔶 CUSTOM GRADIENT HEADER WITH EDIT BUTTON
                  Stack(
                    children: [
                      Container(
                        height: 280,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              ProfileScreen.primaryColor,
                              Colors.orangeAccent,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Profile Image or Icon
                            profileImage != null && profileImage!.isNotEmpty
                                ? CircleAvatar(
                                    radius: 50,
                                    backgroundImage: NetworkImage(
                                      baseurl + profileImage!,
                                    ),
                                  )
                                : const CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.person,
                                      color: ProfileScreen.primaryColor,
                                      size: 60,
                                    ),
                                  ),
                            const SizedBox(height: 10),
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Member since: ${DateFormat('MMM yyyy').format(DateTime.now().subtract(const Duration(days: 365)))}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ✏ EDIT BUTTON ON HEADER (Top-Right)
                      Positioned(
                        right: 16,
                        top: 40,
                        child: InkWell(
                          onTap: () async {
                            final updatedData = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfileScreen(
                                  currentData: {
                                    'name': name,
                                    'username': username,
                                    'age': age,
                                    'contact': contact,
                                    'email': email,
                                  },
                                ),
                              ),
                            );

                            if (updatedData != null &&
                                updatedData is Map<String, dynamic>) {
                              // Call API to update profile and refresh
                              final success = await _updateProfileData(
                                updatedData,
                              );

                              if (success) {
                                await _fetchProfileData(); // Refresh data from API
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Profile updated successfully",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Failed to update profile"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),

                      // Refresh Button
                      Positioned(
                        left: 16,
                        top: 40,
                        child: InkWell(
                          onTap: _fetchProfileData,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // 🧾 User Info Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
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
                        children: [
                          _buildProfileRow(
                            Icons.person,
                            l10n.translate("full_name"),
                            name,
                          ),
                          _buildProfileRow(
                            Icons.alternate_email,
                            l10n.translate("email"),
                            email,
                          ),
                          _buildProfileRow(
                            Icons.cake,
                            l10n.translate("age"),
                            age,
                          ),
                          _buildProfileRow(
                            Icons.phone,
                            l10n.translate("contact"),
                            contact,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🌐 LANGUAGE SWITCH BUTTON
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                      child: ListTile(
                        leading: const Icon(
                          Icons.language,
                          color: ProfileScreen.primaryColor,
                        ),
                        title: Text(
                          l10n.translate("multilingual"),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          Localizations.localeOf(context).languageCode == 'en'
                              ? "English"
                              : "Malayalam",
                        ),
                        trailing: Switch(
                          value:
                              Localizations.localeOf(context).languageCode ==
                              'ml',
                          activeColor: ProfileScreen.primaryColor,
                          onChanged: (value) {
                            if (value) {
                              MyApp.appLocale.value = const Locale('ml');
                            } else {
                              MyApp.appLocale.value = const Locale('en');
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 🔴 LOGOUT BUTTON
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: ProfileScreen.primaryColor,
                        ),
                        onPressed: _logout,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.logout, color: Colors.white),
                            const SizedBox(width: 10),
                            Text(
                              l10n.translate("logout"),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30), // Extra padding at bottom
                ],
              ),
            ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: ProfileScreen.primaryColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: ProfileScreen.primaryColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
 