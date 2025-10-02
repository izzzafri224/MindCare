import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'scheduling_status_page.dart'; // Import the new scheduling status page

class CounselingPage extends StatefulWidget {
  final String uid;  // Add this

  const CounselingPage({super.key, required this.uid});

  @override
  State<CounselingPage> createState() => _CounselingPageState();
}

class _CounselingPageState extends State<CounselingPage> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String? selectedCounselor;

  final databaseRef = FirebaseDatabase.instance.ref().child('counseling_schedules');

  final Map<String, Map<String, String>> counselorDetails = {
    'Dr. Aisha': {
      'Office': 'Room 101, Building A',
      'Designation': 'Clinical Psychologist',
      'Email': 'aisha@uniten.edu.my',
      'Contact No.': '012-6710659',
    },
    'Mr. John': {
      'Office': 'Room 202, Building B',
      'Designation': 'Licensed Therapist',
      'Email': 'john@uniten.edu.my',
      'Contact No.': '019-3737345',
    },
    'Ms. Lee': {
      'Office': 'Room 303, Building C',
      'Designation': 'Counseling Specialist',
      'Email': 'lee@uniten.edu.my',
      'Contact No.': '011-10786650',
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          "Schedule Counseling",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.white),
        //   onPressed: () => Navigator.pop(context),
        // ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Schedule Status Button - placed above Schedule button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SchedulingStatusPage(uid: widget.uid)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'View Scheduling Status',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            
            _buildButton(
              icon: Icons.calendar_today,
              label: selectedDate == null
                  ? 'Select Date'
                  : 'Date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
              onTap: _pickDate,
            ),
            const SizedBox(height: 20),
            _buildButton(
              icon: Icons.access_time,
              label: selectedTime == null
                  ? 'Select Time'
                  : 'Time: ${selectedTime!.format(context)}',
              onTap: _pickTime,
            ),
            const SizedBox(height: 20),
            _buildDropdown(),
            const SizedBox(height: 12),
            if (selectedCounselor != null) _buildCounselorDetails(),
            const Spacer(),
            ElevatedButton(
              onPressed: _confirmSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Schedule',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 24),
      label: Text(label),
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal.shade300,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedCounselor,
      hint: const Text("Select Counselor"),
      items: counselorDetails.keys
          .map((counselor) => DropdownMenuItem(value: counselor, child: Text(counselor)))
          .toList(),
      onChanged: (value) => setState(() => selectedCounselor = value),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade200,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildCounselorDetails() {
    final details = counselorDetails[selectedCounselor]!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Office: ${details['Office']}', style: const TextStyle(fontSize: 16)),
          Text('Designation: ${details['Designation']}', style: const TextStyle(fontSize: 16)),
          Text('Email: ${details['Email']}', style: const TextStyle(fontSize: 16)),
          Text('Contact No.: ${details['Contact No.']}', style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  Future<void> _confirmSchedule() async {
  if (selectedDate != null && selectedTime != null && selectedCounselor != null) {
    Map<String, dynamic> scheduleData = {
      'uid': widget.uid,  // Add this line - this was missing!
      'date': selectedDate!.toIso8601String(),
      'time': selectedTime!.format(context),
      'counselor': selectedCounselor,
      'timestamp': DateTime.now().toIso8601String(),
    };

    try {
      await databaseRef.push().set(scheduleData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Counseling scheduled with $selectedCounselor")),
      );

      setState(() {
        selectedDate = null;
        selectedTime = null;
        selectedCounselor = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to schedule: $e")),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please fill in all fields")),
    );
  }
}
}
