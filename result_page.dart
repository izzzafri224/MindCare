// // result_page.dart
// import 'package:flutter/material.dart';

// class ResultPage extends StatelessWidget {
//   final String testType;
//   final Map<String, dynamic> scoreBreakdown;

//   const ResultPage({super.key, required this.testType, required this.scoreBreakdown});

//   String getSeverityLabel(String scale, int score) {
//     // Define ranges (can be fine-tuned as per standard guidelines)
//     switch (testType) {
//       case 'DASS':
//         if (scale == 'Depression') {
//           if (score >= 0 && score <= 9) return 'Normal';
//           if (score <= 13) return 'Mild';
//           if (score <= 20) return 'Moderate';
//           if (score <= 27) return 'Severe';
//           return 'Extremely Severe';
//         } else if (scale == 'Anxiety') {
//           if (score <= 7) return 'Normal';
//           if (score <= 9) return 'Mild';
//           if (score <= 14) return 'Moderate';
//           if (score <= 19) return 'Severe';
//           return 'Extremely Severe';
//         } else if (scale == 'Stress') {
//           if (score <= 14) return 'Normal';
//           if (score <= 18) return 'Mild';
//           if (score <= 25) return 'Moderate';
//           if (score <= 33) return 'Severe';
//           return 'Extremely Severe';
//         }
//         break;
//       case 'GAD-7':
//         if (score <= 4) return 'Minimal Anxiety';
//         if (score <= 9) return 'Mild Anxiety';
//         if (score <= 14) return 'Moderate Anxiety';
//         return 'Severe Anxiety';
//       case 'PHQ-9':
//         if (score <= 4) return 'Minimal Depression';
//         if (score <= 9) return 'Mild Depression';
//         if (score <= 14) return 'Moderate Depression';
//         if (score <= 19) return 'Moderately Severe Depression';
//         return 'Severe Depression';
//     }
//     return 'N/A';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.teal,
//         title: const Text('Assessment Results', style: TextStyle(color: Colors.white)),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('$testType Result', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 20),
//             if (testType == 'DASS')
//               ...['Depression', 'Anxiety', 'Stress'].map((scale) => _buildResultCard(scale, scoreBreakdown[scale]))
//             else
//               _buildResultCard(testType, scoreBreakdown[testType]),
//             const SizedBox(height: 40),
//             Center(
//               child: ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Back to Home'),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildResultCard(String title, int score) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: ListTile(
//         title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Text('Score: $score\nSeverity: ${getSeverityLabel(title, score)}'),
//       ),
//     );
//   }
// }
