import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class TestPage extends StatefulWidget {
  final String uid; // User ID for session management
  const TestPage({super.key, required this.uid});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  String? selectedTest;
  Map<int, int> selectedAnswers = {};
  late final DatabaseReference database;

  final Map<String, String> testDescriptions = {
    'DASS':
        'The Depression Anxiety Stress Scales (DASS-21) measures the severity of depression, anxiety, and stress symptoms through 21 questions. '
        'It evaluates mood, panic symptoms, and stress levels experienced over the past week to identify areas needing attention or treatment.',
    'GAD-7':
        'The Generalized Anxiety Disorder 7-item scale (GAD-7) screens for generalized anxiety disorder by asking 7 questions about persistent worry, '
        'tension, and physical symptoms like restlessness and irritability to detect anxiety severity.',
    'PHQ-9':
        'The Patient Health Questionnaire-9 (PHQ-9) assesses the severity of depressive symptoms with 9 questions, '
        'covering mood, sleep, appetite, energy levels, and thoughts of self-harm over the past two weeks to help diagnose depression and monitor treatment.',
    'PCL-5':
        'The PTSD Checklist for DSM-5 (PCL-5) is a 20-item self-report measure assessing the presence and severity of PTSD symptoms. '
        'It evaluates how much each symptom has bothered the person in the past month.',
    'ISI':
        'The Insomnia Severity Index (ISI) is a 7-item questionnaire used to assess the nature, severity, and impact of insomnia. '
        'It helps determine the level of sleep difficulties and the need for further intervention.',
  };

  final Map<String, List<String>> questions = {
    'DASS': [
      'I found it hard to wind down',
      'I was aware of dryness of my mouth',
      'I couldn’t seem to experience any positive feeling at all',
      'I experienced breathing difficulty',
      'I found it difficult to work up the initiative to do things',
      'I tended to over-react to situations',
      'I experienced trembling (e.g., in the hands)',
      'I felt that I was using a lot of nervous energy',
      'I was worried about situations in which I might panic',
      'I felt that I had nothing to look forward to',
      'I found myself getting agitated',
      'I found it difficult to relax',
      'I felt down-hearted and blue',
      'I was intolerant of anything that kept me from getting on with what I was doing',
      'I felt I was close to panic',
      'I was unable to become enthusiastic about anything',
      'I felt I wasn’t worth much as a person',
      'I felt that I was rather touchy',
      'I was aware of the action of my heart in the absence of physical exertion',
      'I felt scared without any good reason',
      'I felt that life was meaningless',
    ],
    'GAD-7': [
      'Feeling nervous, anxious or on edge',
      'Not being able to stop or control worrying',
      'Worrying too much about different things',
      'Trouble relaxing',
      'Being so restless that it is hard to sit still',
      'Becoming easily annoyed or irritable',
      'Feeling afraid as if something awful might happen',
    ],
    'PHQ-9': [
      'Little interest or pleasure in doing things',
      'Feeling down, depressed, or hopeless',
      'Trouble falling or staying asleep, or sleeping too much',
      'Feeling tired or having little energy',
      'Poor appetite or overeating',
      'Feeling bad about yourself — or that you are a failure or have let yourself or your family down',
      'Trouble concentrating on things, such as reading the newspaper or watching television',
      'Moving or speaking so slowly that other people could have noticed. Or the opposite — being so fidgety or restless that you have been moving a lot more than usual',
      'Thoughts that you would be better off dead or of hurting yourself in some way',
    ],
    'PCL-5': [
      'Repeated, disturbing memories, thoughts, or images of a stressful experience?',
      'Repeated, disturbing dreams of the experience?',
      'Suddenly acting or feeling as if the stressful experience were happening again?',
      'Feeling very upset when something reminded you of the experience?',
      'Having strong physical reactions when reminded of the experience?',
      'Avoiding memories, thoughts, or feelings related to the experience?',
      'Avoiding external reminders (people, places, conversations)?',
      'Trouble remembering important parts of the experience?',
      'Negative beliefs about yourself, others, or the world?',
      'Blaming yourself or others for the stressful experience?',
      'Strong negative feelings (fear, horror, anger, guilt, shame)?',
      'Loss of interest in activities you used to enjoy?',
      'Feeling distant or cut off from other people?',
      'Trouble experiencing positive feelings?',
      'Irritable behavior, angry outbursts, or aggressive behavior?',
      'Taking too many risks or doing things that could cause harm?',
      'Being “superalert” or watchful?',
      'Feeling jumpy or easily startled?',
      'Having difficulty concentrating?',
      'Trouble falling or staying asleep?',
    ],
    'ISI': [
      'Difficulty falling asleep',
      'Difficulty staying asleep',
      'Problems waking up too early',
      'Satisfaction with current sleep pattern',
      'How noticeable is your sleep problem to others?',
      'Worry about your sleep problem',
      'Impact of sleep difficulty on daily functioning',
    ],
  };

  @override
  void initState() {
    super.initState();
    // Use user-specific path to isolate each user's assessments
    database = FirebaseDatabase.instance.ref('assessments/${widget.uid}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text(
          selectedTest == null ? 'Mental Health Assessment' : '$selectedTest Test',
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: selectedTest == null
          ? _buildAssessmentSelection()
          : _buildAssessmentForm(selectedTest!),
    );
  }

  Widget _buildAssessmentSelection() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "Select Assessment Type:",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...testDescriptions.entries.map((entry) {
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: _getAssessmentIcon(entry.key),
              title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(entry.value),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time),
                  Text(_getEstimatedTime(entry.key)),
                ],
              ),
              onTap: () => setState(() {
                selectedTest = entry.key;
                selectedAnswers = {};
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAssessmentForm(String testType) {
    final testQuestions = questions[testType]!;
    final int scaleMax = (testType == 'PCL-5' || testType == 'ISI') ? 5 : 4;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        Text(
          "Please read each statement and select a number 0–${scaleMax - 1} that indicates how much it applied to you recently.",
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 20),
        ...List.generate(testQuestions.length, (index) {
          String question = testQuestions[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                "${index + 1}. $question",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: List.generate(scaleMax, (i) {
                  return ChoiceChip(
                    label: Text('$i'),
                    selected: selectedAnswers[index] == i,
                    onSelected: (selected) {
                      setState(() {
                        selectedAnswers[index] = i;
                      });
                    },
                    selectedColor: Colors.teal.shade300,
                  );
                }),
              ),
            ],
          );
        }),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () async {
            if (selectedAnswers.length != questions[selectedTest]?.length) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please answer all questions before submitting.")),
              );
              return;
            }

            int totalScore = selectedAnswers.values.fold(0, (a, b) => a + b);

            Map<String, dynamic> submissionData = {
              "testType": selectedTest,
              "answers": selectedAnswers.map((k, v) => MapEntry(k.toString(), v)),
              "totalScore": totalScore,
              "timestamp": DateTime.now().toIso8601String(),
            };

            try {
              await database.push().set(submissionData);

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Assessment submitted successfully!")),
              );

              setState(() {
                selectedTest = null;
                selectedAnswers.clear();
              });
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Failed to submit assessment: $e")),
              );
            }
          },
          child: const Text("Submit Assessment"),
        ),
      ],
    );
  }

  Widget _getAssessmentIcon(String testType) {
    switch (testType) {
      case 'DASS':
        return const Icon(Icons.sentiment_neutral, color: Colors.blue);
      case 'GAD-7':
        return const Icon(Icons.sentiment_very_dissatisfied, color: Colors.orange);
      case 'PHQ-9':
        return const Icon(Icons.sentiment_dissatisfied, color: Colors.red);
      case 'PCL-5':
        return const Icon(Icons.security, color: Colors.purple);
      case 'ISI':
        return const Icon(Icons.nightlight_round, color: Colors.green);
      default:
        return const Icon(Icons.help, color: Colors.grey);
    }
  }

  String _getEstimatedTime(String testType) {
    switch (testType) {
      case 'DASS':
        return "10 minutes";
      case 'GAD-7':
        return "5 minutes";
      case 'PHQ-9':
        return "5 minutes";
      case 'PCL-5':
        return "8 minutes";
      case 'ISI':
        return "5 minutes";
      default:
        return "Unknown";
    }
  }
}
