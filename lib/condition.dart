import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobile_air_quality/history.dart';

class ConditionScreen extends StatefulWidget {
  final Function(double, double) onSensorDataChanged;

  const ConditionScreen({required this.onSensorDataChanged});

  @override
  _ConditionScreenState createState() => _ConditionScreenState();
}

class _ConditionScreenState extends State<ConditionScreen> {
  double ammoniaLevel = 0.0;
  double co2Level = 0.0;
  Timer? timer;
  bool _alertShowing = false;


  final String espIPco2 = 'http://10.86.0.40';
  final String espIPammonia = 'http://10.86.0.16';

  @override
  void initState() {
    super.initState();
    fetchco2Data();
    fetchammoniaData();
    timer = Timer.periodic(Duration(seconds: 3), (_) {
      fetchco2Data();
      fetchammoniaData();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> fetchco2Data() async {
    try {
      final response = await http.get(Uri.parse('$espIPco2/readings'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        double co2Value = (data['co2'] ?? 0).toDouble();

        setState(() {
          co2Level = co2Value;
        });


        widget.onSensorDataChanged(co2Value, ammoniaLevel);


        await DatabaseHelper().insertReading(
          DateTime.now().toIso8601String(),
          co2Value,
          ammoniaLevel,
        );

        _checkAlerts(co2Value, ammoniaLevel);
      } else {
        print("Failed to fetch CO₂ data: ${response.statusCode}");
      }
    } catch (e) {
      print("Fetch CO₂ failed: $e");
    }
  }

  Future<void> fetchammoniaData() async {
    try {
      final response = await http.get(Uri.parse('$espIPammonia/readings'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        double nh3Value = (data['ammonia'] ?? 0).toDouble();

        setState(() {
          ammoniaLevel = nh3Value;
        });


        widget.onSensorDataChanged(co2Level, nh3Value);


        await DatabaseHelper().insertReading(
          DateTime.now().toIso8601String(),
          co2Level,
          nh3Value,
        );

        _checkAlerts(co2Level, nh3Value);
      } else {
        print("Failed to fetch ammonia data: ${response.statusCode}");
      }
    } catch (e) {
      print("Fetch ammonia failed: $e");
    }
  }



  void _checkAlerts(double co2, double nh3) {
    if (co2 > 3000) {
      _showAlert('High CO₂ Level', 'CO₂ is above 3000 ppm! Immediate action needed.');
    } else if (co2 > 2000) {
      _showAlert('Moderate CO₂ Level', 'CO₂ is between 2001 and 3000 ppm. Improve ventilation.');
    }

    if (nh3 > 25) {
      _showAlert('High Ammonia Level', 'Ammonia is above 25 ppm! Immediate action needed.');
    } else if (nh3 > 10) {
      _showAlert('Moderate Ammonia Level', 'Ammonia is between 11 and 25 ppm. Take precautions.');
    }
  }

  void _showAlert(String title, String message) {
    if (_alertShowing) return;
    _alertShowing = true;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: TextStyle(color: Color(0xFF60B574))),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              _alertShowing = false;
              Navigator.of(context).pop();
            },
            child: Text('OK', style: TextStyle(color: Color(0xFF60B574))),
          ),
        ],
      ),
    );
  }

  double _normalizeCO2(double ppm) => (ppm >= 4000) ? 1.0 : (ppm <= 0) ? 0.0 : ppm / 4000;
  double _normalizeAmmonia(double ppm) => (ppm >= 50) ? 1.0 : (ppm <= 0) ? 0.0 : ppm / 50;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Condition', style: TextStyle(color: Color(0xFF60B574))),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Color(0xFF60B574)),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SensorIndicator(label: 'CO₂', value: co2Level, normalize: _normalizeCO2),
              SensorIndicator(label: 'NH₃', value: ammoniaLevel, normalize: _normalizeAmmonia),
            ],
          ),
        ),
      ),
    );
  }
}

class SensorIndicator extends StatelessWidget {
  final String label;
  final double value;
  final double Function(double) normalize;

  const SensorIndicator({
    required this.label,
    required this.value,
    required this.normalize,
  });

  @override
  Widget build(BuildContext context) {
    double normalized = normalize(value);

    final bool isCO2 = label.toLowerCase().contains('co');
    final Color progressColor = isCO2 ? Color(0xFF0BBEDE) : Colors.red;
    final Color backgroundColor = isCO2 ? Color(0xFFB0E0F5) : Color(0xFFF5B0B0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25.0),
      child: Column(
        children: [
          CircularPercentIndicator(
            radius: 110.0,
            lineWidth: 15.0,
            animation: true,
            percent: normalized.clamp(0.0, 1.0),
            center: Text(
              "$label\n${value.toStringAsFixed(isCO2 ? 0 : 1)} ppm",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22.0,
                color: Color(0xFF60B574),
              ),
            ),
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: progressColor,
            backgroundColor: backgroundColor,
          ),
        ],
      ),
    );
  }
}

