import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SchedulingStatusPage extends StatefulWidget {
  final String uid;
  const SchedulingStatusPage({super.key, required this.uid});

  @override
  State<SchedulingStatusPage> createState() => _SchedulingStatusPageState();
}

class _SchedulingStatusPageState extends State<SchedulingStatusPage> {
  final databaseRef = FirebaseDatabase.instance.ref().child('counseling_schedules');
  List<Map<String, dynamic>> schedules = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  Future<void> _fetchSchedules() async {
  setState(() => loading = true);

  try {
    debugPrint('Fetching schedules for UID: ${widget.uid}');
    
    // First, let's check if there's any data at all in the database
    final allDataSnapshot = await databaseRef.get();
    debugPrint('Database has data: ${allDataSnapshot.exists}');
    if (allDataSnapshot.exists) {
      debugPrint('All data structure: ${allDataSnapshot.value}');
    }

    // Query for user-specific data
    final snapshot = await databaseRef
        .orderByChild('uid')
        .equalTo(widget.uid)
        .get();

    debugPrint('User query result exists: ${snapshot.exists}');
    debugPrint('User query data: ${snapshot.value}');

    if (!mounted) return;

    if (!snapshot.exists || snapshot.value == null) {
      debugPrint('No data found for UID: ${widget.uid}');
      setState(() {
        schedules = [];
        loading = false;
      });
      return;
    }

    final value = snapshot.value;
    List<Map<String, dynamic>> loaded = [];

    if (value is Map) {
      debugPrint('Processing ${value.length} entries...');
      value.forEach((key, val) {
        debugPrint('Entry key: $key, value: $val, value type: ${val.runtimeType}');
        if (val is Map) {
          final map = Map<String, dynamic>.from(val);
          map['key'] = key; // Store the key for deletion
          loaded.add(map);
          debugPrint('Successfully added entry: $map');
        } else {
          debugPrint('Skipping entry $key - not a Map: ${val.runtimeType}');
        }
      });
    } else {
      debugPrint('Unexpected data type: ${value.runtimeType}');
    }

    // Sort by timestamp
    loaded.sort((a, b) {
      final aTime = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime.now();
      final bTime = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime.now();
      return bTime.compareTo(aTime);
    });

    debugPrint('Final loaded schedules: ${loaded.length}');
    for (int i = 0; i < loaded.length; i++) {
      debugPrint('Schedule $i: ${loaded[i]}');
    }

    setState(() {
      schedules = loaded;
      loading = false;
    });
  } catch (e, stackTrace) {
    debugPrint('Error fetching schedules: $e');
    debugPrint('Stack trace: $stackTrace');
    if (!mounted) return;
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Failed to fetch schedules: $e")),
    );
  }
}

  Future<void> _cancelSchedule(String key) async {
    try {
      await databaseRef.child(key).remove();
      if (!mounted) return;
      setState(() {
        schedules.removeWhere((schedule) => schedule['key'] == key);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Schedule canceled successfully")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to cancel schedule: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheduling Status'),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back to Schedule Counseling',
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : schedules.isEmpty
              ? const Center(child: Text('No counseling schedules found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    final date = schedule['date'] ?? '';
                    final time = schedule['time'] ?? '';
                    final counselor = schedule['counselor'] ?? '';
                    final key = schedule['key'];

                    DateTime? dateTime;
                    try {
                      dateTime = DateTime.parse(date);
                    } catch (_) {
                      dateTime = null;
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Counselor: $counselor',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Date: ${dateTime != null ? "${dateTime.day}/${dateTime.month}/${dateTime.year}" : date}',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            Text(
                              'Time: $time',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _cancelSchedule(key),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Cancel Schedule',
                                style: TextStyle(fontSize: 14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
