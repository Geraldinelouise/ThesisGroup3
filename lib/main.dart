import 'package:flutter/material.dart';
import 'dart:async';

import 'package:mobile_air_quality/recommendation.dart';
import 'package:mobile_air_quality/history.dart';
import 'package:mobile_air_quality/condition.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper().initDB();
  runApp(MySimpleCoopApp());
}

class MySimpleCoopApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Coop Monitor',
      theme: ThemeData(
        primaryColor: Color(0xFF60B574),
        colorScheme: ColorScheme.light(
          primary: Color(0xFF60B574),
          secondary: Color(0xFF0BBEDE),
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF0BBEDE)),
          bodyMedium: TextStyle(color: Color(0xFF60B574)),
          headlineMedium: TextStyle(color: Colors.white),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToMainScreen();
  }

  _navigateToMainScreen() async {
    await Future.delayed(Duration(seconds: 3));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainScreen()),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset('assets/logo.png', width: 200),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  double co2 = 0;
  double ammonia = 0;

  void updateSensorData(double newCo2, double newAmmonia) {
    setState(() {
      co2 = newCo2;
      ammonia = newAmmonia;
    });
  }

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      HomeScreen(co2: co2, ammonia: ammonia),
      ConditionScreen(onSensorDataChanged: updateSensorData),
      RecommendScreen(),
      HistoryScreen(),
    ]);
  }

  @override
  Widget build(BuildContext context) {

    _screens[0] = HomeScreen(co2: co2, ammonia: ammonia);

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Condition'),
          BottomNavigationBarItem(icon: Icon(Icons.recommend), label: 'Recommend'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
        selectedItemColor: Color(0xFF0BBEDE),
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}

class SensorData {
  static String getCoopCondition(double co2, double ammonia) {
    bool co2Optimal = co2 <= 2000;
    bool nh3Optimal = ammonia <= 10;
    bool co2High = co2 > 3000;
    bool nh3High = ammonia > 25;

    if (co2High || nh3High) return 'Unstable';
    if (co2Optimal && nh3Optimal) return 'Optimal';
    return 'Moderate';
  }

  static String getStatusIcon(double value, String type) {
    if (type == "CO2") {
      if (value > 3000) return '❌';
      if (value > 2000) return '⚠️';
      return '✅';
    } else {
      if (value > 25) return '❌';
      if (value > 10) return '⚠️';
      return '✅';
    }
  }
}

class HomeScreen extends StatelessWidget {
  final double co2;
  final double ammonia;

  const HomeScreen({required this.co2, required this.ammonia});

  @override
  Widget build(BuildContext context) {
    String condition = SensorData.getCoopCondition(co2, ammonia);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Home', style: TextStyle(color: Color(0xFF60B574))),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Color(0xFF60B574)),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Coop', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF60B574))),
            SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Image.asset('assets/coop.png', width: 120),
                  SizedBox(height: 8),
                  Text("Coop's Condition: $condition", style: TextStyle(fontSize: 18, color: Colors.black)),
                ],
              ),
            ),
            SizedBox(height: 32),
            Text('Air Quality', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF60B574))),
            SizedBox(height: 12),
            QualityTile(title: 'Carbon Dioxide', statusIcon: SensorData.getStatusIcon(co2, "CO2")),
            SizedBox(height: 8),
            QualityTile(title: 'Ammonia', statusIcon: SensorData.getStatusIcon(ammonia, "NH3")),
          ],
        ),
      ),
    );
  }
}

class QualityTile extends StatelessWidget {
  final String title;
  final String statusIcon;

  const QualityTile({required this.title, required this.statusIcon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.air, color: Color(0xFF60B574)),
          SizedBox(width: 12),
          Expanded(child: Text(title, style: TextStyle(color: Colors.black))),
          Text(statusIcon, style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}



