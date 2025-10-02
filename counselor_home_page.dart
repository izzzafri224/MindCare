import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class CounselorHomePage extends StatefulWidget {
  const CounselorHomePage({super.key});

  @override
  CounselorHomePageState createState() => CounselorHomePageState();
}

class CounselorHomePageState extends State<CounselorHomePage> {
  bool loading = true;
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();
  Map<String, bool> expandedUsers = {}; // Track which users are expanded
  Map<String, Map<String, dynamic>> userDetails = {}; // Store user details

  @override
  void initState() {
    super.initState();
    _fetchUsersData();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsersData() async {
    try {
      final snapshot = await FirebaseDatabase.instance.ref('users').get();

      if (!mounted) return;

      if (snapshot.exists && snapshot.value != null) {
        final value = snapshot.value as Map<dynamic, dynamic>;
        List<Map<String, dynamic>> loadedUsers = [];

        value.forEach((key, val) {
          if (val is Map) {
            Map<String, dynamic> user = Map<String, dynamic>.from(val);
            user['uid'] = key;
            loadedUsers.add(user);
          }
        });

        setState(() {
          users = loadedUsers;
          filteredUsers = loadedUsers;
          loading = false;
        });
      } else {
        setState(() {
          users = [];
          filteredUsers = [];
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching users: $e")),
      );
    }
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredUsers = users.where((user) {
        final name = (user['name'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    });
  }

  Future<void> _toggleUserDetails(String uid) async {
    if (expandedUsers[uid] == true) {
      // If already expanded, collapse it
      setState(() {
        expandedUsers[uid] = false;
      });
    } else {
      // If not expanded, fetch details and expand
      await _fetchUserDetails(uid);
      setState(() {
        expandedUsers[uid] = true;
      });
    }
  }

  Future<void> _fetchUserDetails(String uid) async {
    try {
      // Fetch assessment data
      final assessmentSnapshot = await FirebaseDatabase.instance
          .ref('assessments')
          .child(uid)
          .get();
          
      // Fetch counseling schedules
      final schedulesSnapshot = await FirebaseDatabase.instance
          .ref('counseling_schedules')
          .get();

      if (!mounted) return;

      Map<String, dynamic>? fetchedAssessment;
      if (assessmentSnapshot.exists && assessmentSnapshot.value != null) {
        fetchedAssessment = Map<String, dynamic>.from(assessmentSnapshot.value as Map);
      }

      List<Map<String, dynamic>> fetchedSchedules = [];
      if (schedulesSnapshot.exists && schedulesSnapshot.value != null) {
        final schedulesData = schedulesSnapshot.value as Map<dynamic, dynamic>;
        
        // Debug info to show in UI instead of console
        String debugInfo = "DEBUG: Looking for userId: $uid\n";
        debugInfo += "DEBUG: Found ${schedulesData.length} total schedules\n";
        
        schedulesData.forEach((key, val) {
          if (val is Map) {
            Map<String, dynamic> schedule = Map<String, dynamic>.from(val);
            schedule['key'] = key;
            
            // Try multiple possible field names for user ID
            String? scheduleUserId;
            List<String> availableFields = schedule.keys.toList();
            
            if (schedule['userId'] != null) {
              scheduleUserId = schedule['userId'].toString();
            } else if (schedule['user_id'] != null) {
              scheduleUserId = schedule['user_id'].toString();
            } else if (schedule['uid'] != null) {
              scheduleUserId = schedule['uid'].toString();
            } else if (schedule['userUid'] != null) {
              scheduleUserId = schedule['userUid'].toString();
            } else if (schedule['patient_id'] != null) {
              scheduleUserId = schedule['patient_id'].toString();
            } else if (schedule['patientId'] != null) {
              scheduleUserId = schedule['patientId'].toString();
            }
            
            debugInfo += "Schedule $key fields: ${availableFields.join(', ')}\n";
            debugInfo += "Found userId: $scheduleUserId\n";
            
            if (scheduleUserId == uid) {
              fetchedSchedules.add(schedule);
            }
          }
        });
        
        // Store debug info for display
        setState(() {
          userDetails[uid] = {
            'assessmentData': fetchedAssessment,
            'counselingSchedules': fetchedSchedules,
            'debugInfo': debugInfo,
          };
        });
        return; // Exit early since we've already set the state
      }

      setState(() {
        userDetails[uid] = {
          'assessmentData': fetchedAssessment,
          'counselingSchedules': fetchedSchedules,
        };
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching user details: $e")),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.pop(context);
  }

  Widget _buildUserDetailsCard(Map<String, dynamic> user) {
    final uid = user['uid'];
    final details = userDetails[uid];
    
    if (details == null) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Personal Information
          _buildDetailSection(
            'Personal Information',
            [
              'Name: ${user['name'] ?? 'N/A'}',
              'Email: ${user['email'] ?? 'N/A'}',
              'Gender: ${user['gender'] ?? 'N/A'}',
              'Age: ${user['age'] ?? 'N/A'}',
              'Blood Type: ${user['bloodType'] ?? 'N/A'}',
              'Height: ${user['height'] ?? 'N/A'}',
              'Weight: ${user['weight'] ?? 'N/A'}',
              'Education Level: ${user['educationLevel'] ?? 'N/A'}',
              'Income Range: ${user['incomeRange'] ?? 'N/A'}',
              'Any Disease: ${user['anyDisease'] ?? 'N/A'}',
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Assessment Results
          _buildDetailSection(
            'Assessment Results',
            _formatAssessmentResults(details['assessmentData'] as Map<String, dynamic>?),
          ),
          
          const SizedBox(height: 16),
          
          // Counseling Schedules
          _buildCounselingSchedules(
            details['counselingSchedules'] as List<Map<String, dynamic>>,
            details['debugInfo'] as String?,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 4),
          child: Text(
            '• $item',
            style: const TextStyle(color: Colors.black87),
          ),
        )),
      ],
    );
  }

  Widget _buildCounselingSchedules(List<Map<String, dynamic>> schedules, String? debugInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Counseling Schedules (${schedules.length} found)', // Show count for debugging
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        
        // Show debug info if available
        // if (debugInfo != null)
        //   Container(
        //     margin: const EdgeInsets.only(bottom: 12),
        //     padding: const EdgeInsets.all(8),
        //     decoration: BoxDecoration(
        //       color: Colors.yellow[50],
        //       border: Border.all(color: Colors.orange[300]!),
        //       borderRadius: BorderRadius.circular(4),
        //     ),
        //     child: Text(
        //       debugInfo,
        //       style: TextStyle(
        //         fontSize: 10,
        //         fontFamily: 'monospace',
        //         color: Colors.orange[800],
        //       ),
        //     ),
        //   ),
        
        if (schedules.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Text('• No counseling schedules found'),
          )
        else
          ...schedules.map((schedule) => Container(
            margin: const EdgeInsets.only(left: 16, bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Counselor: ${schedule['counselor'] ?? 'Unknown'}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text('Date: ${schedule['date'] ?? 'N/A'}'),
                Text('Time: ${schedule['time'] ?? 'N/A'}'),
                Text(
                  'Status: ${schedule['status'] ?? 'Scheduled'}',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )),
      ],
    );
  }

  String _getResultDescription(String testType, int score) {
    String result = '';
    switch (testType) {
      case 'DASS':
        if (score <= 9) result = 'Normal';
        if (score >= 10 && score <= 13) result = 'Mild';
        if (score >= 14 && score <= 20) result = 'Moderate';
        if (score >= 21 && score <= 27) result = 'Severe';
        if (score >= 28) result = 'Extremely Severe';
        break;
      case 'GAD-7':
        if (score <= 4) result = 'Minimal Anxiety';
        if (score >= 5 && score <= 9) result = 'Mild Anxiety';
        if (score >= 10 && score <= 14) result = 'Moderate Anxiety';
        if (score >= 15) result = 'Severe Anxiety';
        break;
      case 'PHQ-9':
        if (score <= 4) result = 'Minimal Depression';
        if (score >= 5 && score <= 9) result = 'Mild Depression';
        if (score >= 10 && score <= 14) result = 'Moderate Depression';
        if (score >= 15 && score <= 19) result = 'Moderately Severe Depression';
        if (score >= 20) result = 'Severe Depression';
        break;
      case 'PCL-5':
        if (score <= 24) result = 'No PTSD';
        if (score >= 25 && score <= 39) result = 'Mild PTSD';
        if (score >= 40 && score <= 59) result = 'Moderate PTSD';
        if (score >= 60) result = 'Severe PTSD';
        break;
      case 'ISI':
        if (score <= 7) result = 'No Insomnia';
        if (score >= 8 && score <= 14) result = 'Subthreshold Insomnia';
        if (score >= 15 && score <= 21) result = 'Clinical Insomnia (Moderate)';
        if (score >= 22) result = 'Severe Insomnia';
        break;
      default:
        result = 'N/A';
        break;
    }
    return result;
  }

  List<String> _formatAssessmentResults(Map<String, dynamic>? assessments) {
    if (assessments == null || assessments.isEmpty) {
      return ['No assessment data available'];
    }
    List<String> results = [];
    assessments.forEach((key, value) {
      if (value is Map) {
        final testType = value['testType'] ?? 'Unknown';
        final score = value['totalScore'] ?? 'N/A';
        int scoreInt = 0;
        if (score is int) {
          scoreInt = score;
        } else if (score is String) {
          scoreInt = int.tryParse(score) ?? 0;
        }
        String description = _getResultDescription(testType, scoreInt);
        results.add('$testType — Score: $scoreInt\nResult: $description');
      } else {
        results.add('$key: $value');
      }
    });
    return results;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _navigateToLogin,
        ),
        title: const Text(
          'User Management',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search users by name or email...',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.blue),
                            ),
                            fillColor: Colors.grey[50],
                            filled: true,
                          ),
                        ),
                      ),
                      
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Expanded(flex: 3, child: Text('User', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87))),
                            Expanded(flex: 3, child: Text('Email', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87))),
                            Expanded(flex: 2, child: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87))),
                          ],
                        ),
                      ),
                      
                      // User List
                      Expanded(
                        child: filteredUsers.isEmpty
                            ? const Center(
                                child: Text(
                                  'No users found',
                                  style: TextStyle(fontSize: 16, color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filteredUsers.length,
                                itemBuilder: (context, index) {
                                  final user = filteredUsers[index];
                                  final userName = user['name'] ?? 'Unknown User';
                                  final userEmail = user['email'] ?? 'No email';
                                  final uid = user['uid'];
                                  final isExpanded = expandedUsers[uid] ?? false;
                                  
                                  return Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(color: Colors.grey[200]!),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            // User Info
                                            Expanded(
                                              flex: 3,
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 20,
                                                    backgroundColor: Colors.teal[100],
                                                    child: Text(
                                                      userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                                                      style: TextStyle(
                                                        color: Colors.teal[700],
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          userName,
                                                          style: const TextStyle(fontWeight: FontWeight.w500),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        Text(
                                                          'ID: ${uid?.substring(0, 8) ?? 'Unknown'}',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: Colors.grey[600],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            
                                            // Email
                                            Expanded(
                                              flex: 3,
                                              child: Text(
                                                userEmail,
                                                style: const TextStyle(color: Colors.black87),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            
                                            // Actions
                                            Expanded(
                                              flex: 2,
                                              child: ElevatedButton.icon(
                                                onPressed: () => _toggleUserDetails(uid),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: isExpanded ? Colors.red[50] : Colors.blue[50],
                                                  foregroundColor: isExpanded ? Colors.red[700] : Colors.blue[700],
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(6),
                                                    side: BorderSide(color: isExpanded ? Colors.red[200]! : Colors.blue[200]!),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                ),
                                                icon: Icon(
                                                  isExpanded ? Icons.visibility_off : Icons.visibility,
                                                  size: 16,
                                                ),
                                                label: Text(
                                                  isExpanded ? 'Hide Details' : 'View Details',
                                                  style: const TextStyle(fontSize: 12),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Expanded Details
                                      if (isExpanded) _buildUserDetailsCard(user),
                                    ],
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}