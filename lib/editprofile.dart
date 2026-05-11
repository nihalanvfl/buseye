import 'package:busbeenew/API/registerAPI.dart';
import 'package:busbeenew/loc.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentData;

  const EditProfileScreen({super.key, required this.currentData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color primaryColor = Color(0xFFF07B11);
  final Dio dio = Dio();

  late TextEditingController nameController;
  // late TextEditingController usernameController;
  late TextEditingController ageController;
  late TextEditingController contactController;
  late TextEditingController emailController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with current data
    nameController = TextEditingController(
      text: widget.currentData['name'] ?? '',
    );
    // usernameController = TextEditingController(text: widget.currentData['username'] ?? '');
    ageController = TextEditingController(
      text: widget.currentData['age']?.toString() ?? '',
    );
    contactController = TextEditingController(
      text: widget.currentData['contact'] ?? '',
    );
    emailController = TextEditingController(
      text: widget.currentData['email'] ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    // usernameController.dispose();
    ageController.dispose();
    contactController.dispose();
    emailController.dispose();
    super.dispose();
  }

  /// ====================== UPDATE PROFILE API ======================
  Future<bool> _updateProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare update data
      final updateData = {
        'user_id': LID,
        'name': nameController.text.trim(),
        // 'username': usernameController.text.trim(),
        'age': ageController.text.trim(),
        'contact': contactController.text.trim(),
        'email': emailController.text.trim(),
      };

      // Call update API
      final response = await dio.post(
        "$baseurl/ProfileAPI/$LID",
        data: updateData,
      );

      if (response.statusCode == 200) {
        // Return updated data
        final resultData = {
          'Name': nameController.text.trim(),
          // 'username': usernameController.text.trim(),
          'Age': ageController.text.trim(),
          'Contact_NO': contactController.text.trim(),
          'Email': emailController.text.trim(),
        };

        Navigator.pop(context, resultData);
        return true;
      }
    } catch (e) {
      print("Error updating profile: $e");
      final l10n = AppLocalization.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${l10n.translate("failed_to_update")}: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
    return false;
  }

  /// ====================== VALIDATE FORM ======================
  bool _validateForm() {
    final l10n = AppLocalization.of(context);
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate("please_enter_name"))),
      );
      return false;
    }

    if (contactController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate("please_enter_contact"))),
      );
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate("please_enter_email"))),
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: Text(
          l10n.translate("edit_profile"),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header Information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // CircleAvatar(
                  //   radius: 40,
                  //   backgroundColor: primaryColor.withOpacity(0.1),
                  //   child: Icon(Icons.person, size: 40, color: primaryColor),
                  // ),
                  // const SizedBox(height: 10),
                  Text(
                    l10n.translate("update_profile_info"),
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Form Fields
            _buildTextField(
              l10n.translate("full_name"),
              nameController,
              Icons.person,
            ),
            // _buildTextField("Username", usernameController, Icons.alternate_email),
            _buildTextField(
              l10n.translate("age"),
              ageController,
              Icons.cake,
              TextInputType.number,
            ),
            _buildTextField(
              l10n.translate("contact"),
              contactController,
              Icons.phone,
              TextInputType.phone,
            ),
            _buildTextField(
              l10n.translate("email"),
              emailController,
              Icons.email,
              TextInputType.emailAddress,
            ),

            const SizedBox(height: 30),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                onPressed: _isLoading
                    ? null
                    : () {
                        if (_validateForm()) {
                          _updateProfile();
                        }
                      },
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            l10n.translate("save_changes"),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 10),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                child: Text(
                  l10n.translate("cancel"),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, [
    TextInputType keyboardType = TextInputType.text,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: primaryColor),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
