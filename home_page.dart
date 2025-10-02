import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'test_page.dart';
import 'progress_page.dart';
import 'profile_page.dart';
import 'counseling_page.dart';

class HomePage extends StatefulWidget {
  final String uid;

  const HomePage({super.key, required this.uid});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    // Initialize pages, passing the uid to those that require user-specific data
    _pages = [
      HomeScreen(onNavigateToTab: _onItemTapped, onLogout: _logout),
      TestPage(uid: widget.uid),
      ProgressPage(uid: widget.uid),
      CounselingPage(uid: widget.uid),
      ProfilePage(uid: widget.uid),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    // AuthGate will automatically handle navigation to login screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          'MindCare',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Test'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Counseling'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final void Function(int) onNavigateToTab;
  final VoidCallback onLogout;

  const HomeScreen({super.key, required this.onNavigateToTab, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Image.asset(
              'assets/MindCare_Icon-removebg-preview.png',
              height: 100,
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to MindCare',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '"Empowering Minds, Enhancing Lives."',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            // Responsive GridView with proper constraints
            LayoutBuilder(
              builder: (context, constraints) {
                // Calculate available width for buttons
                double availableWidth = constraints.maxWidth;
                double buttonSize = (availableWidth - 48) / 2; // 48 = padding + spacing
                
                // Ensure minimum and maximum button sizes
                buttonSize = buttonSize.clamp(120.0, 180.0);
                
                return GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.0,
                  children: [
                    _buildResponsiveButton(
                      'Take Assessment', 
                      Icons.check_circle, 
                      () => onNavigateToTab(1), 
                      Colors.teal.shade300,
                      buttonSize,
                    ),
                    _buildResponsiveButton(
                      'View Progress', 
                      Icons.bar_chart, 
                      () => onNavigateToTab(2), 
                      Colors.teal.shade400,
                      buttonSize,
                    ),
                    _buildResponsiveButton(
                      'Schedule Counseling', 
                      Icons.calendar_today, 
                      () => onNavigateToTab(3), 
                      Colors.teal.shade500,
                      buttonSize,
                    ),
                    _buildResponsiveButton(
                      'Logout', 
                      Icons.exit_to_app, 
                      onLogout, 
                      Colors.teal.shade600,
                      buttonSize,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveButton(
    String label, 
    IconData icon, 
    VoidCallback onPressed, 
    Color color,
    double size,
  ) {
    return SizedBox(
      height: size,
      width: size,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
          padding: const EdgeInsets.all(12),
        ),
        onPressed: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon, 
              color: Colors.white,
              size: size * 0.15, // Icon size relative to button size
            ),
            SizedBox(height: size * 0.05),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: size * 0.08, // Font size relative to button size
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}