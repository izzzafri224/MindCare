import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ProgressPage extends StatefulWidget {
  final String uid; // User ID to filter assessments
  const ProgressPage({super.key, required this.uid});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  late final DatabaseReference database;
  List<AssessmentEntry> assessments = [];
  bool loading = true;
  Set<int> expandedCards = <int>{}; // Track which cards have expanded answers

  @override
  void initState() {
    super.initState();
    // Use user-specific node for data isolation
    database = FirebaseDatabase.instance.ref('assessments/${widget.uid}');
    _fetchAssessments();
  }

  Future<void> _fetchAssessments() async {
    setState(() => loading = true);

    try {
      final snapshot = await database.get();

      if (!mounted) return;

      if (!snapshot.exists || snapshot.value == null) {
        setState(() {
          assessments = [];
          loading = false;
        });
        return;
      }

      final value = snapshot.value;

      if (value is! Map) {
        throw Exception('Expected assessments data as Map, got ${value.runtimeType}');
      }

      List<AssessmentEntry> loaded = [];

      value.forEach((key, val) {
        if (val is Map) {
          final map = <String, dynamic>{};
          val.forEach((k, v) {
            map[k.toString()] = v;
          });
          final entry = _parseAssessment(map);
          if (entry != null) loaded.add(entry);
        }
      });

      // Sort by testType alphabetically then timestamp descending
      loaded.sort((a, b) {
        int cmp = a.testType.compareTo(b.testType);
        if (cmp != 0) return cmp;
        return b.timestamp.compareTo(a.timestamp);
      });

      setState(() {
        assessments = loaded;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch data: $e")),
      );
    }
  }

  AssessmentEntry? _parseAssessment(Map<dynamic, dynamic> map) {
    try {
      final testType = map['testType'] as String?;
      final answersRaw = map['answers'];
      final totalScoreRaw = map['totalScore'];
      final timestampRaw = map['timestamp'];

      if (testType == null || answersRaw == null || totalScoreRaw == null || timestampRaw == null) {
        return null;
      }

      Map<String, dynamic> answers = {};
      if (answersRaw is List) {
        for (int i = 0; i < answersRaw.length; i++) {
          answers[i.toString()] = answersRaw[i];
        }
      } else if (answersRaw is Map) {
        answersRaw.forEach((k, v) {
          answers[k.toString()] = v;
        });
      } else {
        return null;
      }

      int totalScore;
      if (totalScoreRaw is int) {
        totalScore = totalScoreRaw;
      } else if (totalScoreRaw is String) {
        totalScore = int.tryParse(totalScoreRaw) ?? 0;
      } else {
        return null;
      }

      DateTime timestamp;
      if (timestampRaw is String) {
        timestamp = DateTime.parse(timestampRaw);
      } else if (timestampRaw is int) {
        timestamp = DateTime.fromMillisecondsSinceEpoch(timestampRaw);
      } else {
        return null;
      }

      return AssessmentEntry(
        testType: testType,
        answers: answers,
        totalScore: totalScore,
        timestamp: timestamp,
      );
    } catch (_) {
      return null;
    }
  }

  // Function to return description based on the score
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

  // Get maximum possible score for each test type
  int _getMaxScore(String testType) {
    switch (testType) {
      case 'DASS':
        return 63; // 21 questions × 3 points max
      case 'GAD-7':
        return 21; // 7 questions × 3 points max
      case 'PHQ-9':
        return 27; // 9 questions × 3 points max
      case 'PCL-5':
        return 80; // 20 questions × 4 points max
      case 'ISI':
        return 28; // 7 questions × 4 points max
      default:
        return 100; // Default fallback
    }
  }

  // Get color based on severity
  Color _getResultColor(String testType, int score) {
    String result = _getResultDescription(testType, score);
    
    if (result.toLowerCase().contains('normal') || 
        result.toLowerCase().contains('minimal') || 
        result.toLowerCase().contains('no ')) {
      return Colors.green;
    } else if (result.toLowerCase().contains('mild')) {
      return Colors.orange;
    } else if (result.toLowerCase().contains('moderate')) {
      return Colors.deepOrange;
    } else if (result.toLowerCase().contains('severe')) {
      return Colors.red;
    }
    return Colors.grey;
  }

  String _formatDate(DateTime dateTime) {
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        centerTitle: true,
        title: const Text('Assessment Progress', style: TextStyle(color: Colors.white)),
        elevation: 0,
      ),
      backgroundColor: Colors.grey[50],
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : assessments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assessment, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No assessments found',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take your first assessment to see progress here',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: assessments.length,
                  itemBuilder: (context, index) {
                    final assessment = assessments[index];
                    final isExpanded = expandedCards.contains(index);
                    final maxScore = _getMaxScore(assessment.testType);
                    final resultColor = _getResultColor(assessment.testType, assessment.totalScore);
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with test type
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.teal,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${assessment.testType} Test',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.white, // Changed from Colors.teal to Colors.white
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDate(assessment.timestamp.toLocal()),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Score display - like your example
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: resultColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.assessment,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Your Score',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${assessment.totalScore}/$maxScore',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: resultColor.withValues(alpha: 0.1), // Fixed withOpacity to withValues
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: resultColor, width: 1),
                                    ),
                                    child: Text(
                                      _getResultDescription(assessment.testType, assessment.totalScore),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: resultColor, // This will now be visible with the light background
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // View Answer Details Button
                            Center(
                              child: TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    if (isExpanded) {
                                      expandedCards.remove(index);
                                    } else {
                                      expandedCards.add(index);
                                    }
                                  });
                                },
                                icon: Icon(
                                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                  color: Colors.teal,
                                ),
                                label: Text(
                                  isExpanded ? 'Hide Answer Details' : 'View Answer Details',
                                  style: const TextStyle(
                                    color: Colors.teal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            
                            // Expandable Answer Details
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: isExpanded ? null : 0,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 300),
                                opacity: isExpanded ? 1.0 : 0.0,
                                child: isExpanded ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Answer Details:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildAnswersList(assessment.answers),
                                  ],
                                ) : const SizedBox.shrink(),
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

  Widget _buildAnswersList(Map<String, dynamic> answers) {
    final entries = answers.entries.toList();
    entries.sort((a, b) => int.tryParse(a.key)?.compareTo(int.tryParse(b.key) ?? 0) ?? 0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final key = entries[index].key;
          final value = entries[index].value;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${int.tryParse(key) != null ? int.parse(key) + 1 : key}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Changed from Colors.teal to Colors.white
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Answer: $value',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AssessmentEntry {
  final String testType;
  final Map<String, dynamic> answers;
  final int totalScore;
  final DateTime timestamp;

  AssessmentEntry({
    required this.testType,
    required this.answers,
    required this.totalScore,
    required this.timestamp,
  });
}