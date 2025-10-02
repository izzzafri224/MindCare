import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ProfilePage extends StatefulWidget {
  final String uid;

  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String email = "";
  String password = "";
  String name = "";
  String gender = "Male";
  String bloodType = "AB";
  String height = "";
  String weight = "";
  String educationLevel = "Diploma";
  String anyDisease = "None";
  String incomeRange = "< 3000";
  String age = "";
  bool _obscurePassword = true;

  final List<String> bloodTypes = ['A', 'B', 'AB', 'O'];
  final List<String> genderOptions = ['Male', 'Female'];
  final List<String> educationLevels = ['Diploma', 'Degree', 'Master', 'PhD', 'Others'];
  final List<String> diseases = ['None', 'Diabetes', 'Hypertension', 'Asthma', 'Other'];
  final List<String> incomeRanges = ['< 3000', '3000 - 6000', '6000 - 9000', '9000+'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final userRef = FirebaseDatabase.instance.ref().child('users/${widget.uid}');
      final snapshot = await userRef.get();

      if (snapshot.exists && snapshot.value is Map) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);

        setState(() {
          email = data['email'] ?? "";
          password = data['password'] ?? "";
          name = data['name'] ?? "";
          gender = data['gender'] ?? "Male";
          bloodType = data['bloodType'] ?? "AB";
          height = data['height'] ?? "";
          weight = data['weight'] ?? "";
          educationLevel = data['educationLevel'] ?? "Diploma";
          anyDisease = data['anyDisease'] ?? "None";
          incomeRange = data['incomeRange'] ?? "< 3000";
          age = data['age'] ?? "";
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to load profile: $e")));
      }
    }
  }

  Future<void> _updateProfile() async {
    if (email.isEmpty || password.isEmpty || name.isEmpty || height.isEmpty || weight.isEmpty || age.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill all fields")),
        );
      }
      return;
    }

    try {
      final userRef = FirebaseDatabase.instance.ref().child('users/${widget.uid}');
      await userRef.set({
        'email': email,
        'password': password,
        'name': name,
        'gender': gender,
        'bloodType': bloodType,
        'height': height,
        'weight': weight,
        'educationLevel': educationLevel,
        'anyDisease': anyDisease,
        'incomeRange': incomeRange,
        'age': age,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile Updated!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update profile: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Manage Profile', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.white),
        //   onPressed: () => Navigator.pop(context),
        // ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(label: "E-mail", value: email, onChanged: (val) => email = val),
            const SizedBox(height: 20),
            _buildTextField(
              label: "Password",
              value: password,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              onChanged: (val) => password = val,
            ),
            const SizedBox(height: 20),
            _buildTextField(label: "Name", value: name, onChanged: (val) => name = val),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildDropdownField("Gender", genderOptions, gender, (val) => setState(() => gender = val!)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDropdownField("Blood Type", bloodTypes, bloodType, (val) => setState(() => bloodType = val!)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: "Height (cm)",
                    value: height,
                    keyboardType: TextInputType.number,
                    onChanged: (val) => height = val,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    label: "Weight (kg)",
                    value: weight,
                    keyboardType: TextInputType.number,
                    onChanged: (val) => weight = val,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDropdownField("Education Level", educationLevels, educationLevel, (val) => setState(() => educationLevel = val!)),
            const SizedBox(height: 20),
            _buildDropdownField("Any Disease", diseases, anyDisease, (val) => setState(() => anyDisease = val!)),
            const SizedBox(height: 20),
            _buildDropdownField("Income Range", incomeRanges, incomeRange, (val) => setState(() => incomeRange = val!)),
            const SizedBox(height: 20),
            _buildTextField(
              label: "Age",
              value: age,
              keyboardType: TextInputType.number,
              onChanged: (val) => age = val,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _updateProfile,
              child: const Text("Update Profile", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
    required Function(String) onChanged,
  }) {
    final controller = TextEditingController(text: value);
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> options, String value, Function(String?)? onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
