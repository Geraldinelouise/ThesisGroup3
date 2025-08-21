import 'package:flutter/material.dart';




class RecommendScreen extends StatelessWidget {
  final List<GasRecommendation> recommendations = [
    GasRecommendation(title: 'NH3: 0–10 ppm', status: '✅ Optimal', details: [
      'Maintain current ventilation and litter management practices.',
      'Continue regular monitoring to ensure levels remain low.',
    ]),
    GasRecommendation(title: 'NH3: 11–25 ppm', status: '⚠️ Moderate', details: [
      'Enhance ventilation to reduce NH₃ accumulation.',
      'Inspect and repair any water leaks to prevent litter dampness.',
      'Consider using litter amendments to bind ammonia.',
    ]),
    GasRecommendation(title: 'NH3: >25 ppm', status: '❌ High', details: [
      'Implement immediate ventilation improvements.',
      'Remove and replace wet or soiled litter.',
      'Evaluate and adjust stocking density if necessary.',
    ]),
    GasRecommendation(title: 'CO₂: 0–2000 ppm', status: '✅ Optimal', details: [
      'Maintain current ventilation systems.',
      'Continue routine monitoring of CO₂ levels.',
    ]),
    GasRecommendation(title: 'CO₂: 2001–3000 ppm', status: '⚠️ Moderate', details: [
      'Increase ventilation rates to enhance air exchange.',
      'Check for and address any sources of CO₂ accumulation.',
    ]),
    GasRecommendation(title: 'CO₂: >3000 ppm', status: '❌ High', details: [
      'Implement immediate ventilation improvements.',
      'Inspect and service heating systems to ensure proper combustion.',
      'Reduce stocking density if overcrowding is contributing.',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Recommendation', style: TextStyle(color: Color(0xFF60B574))),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: Color(0xFF60B574)),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: recommendations.length,
        itemBuilder: (context, index) {
          final rec = recommendations[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            margin: EdgeInsets.symmetric(vertical: 8),
            child: ExpansionTile(
              title: Text('${rec.title} – ${rec.status}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF60B574))),
              children: rec.details.map((detail) => ListTile(title: Text(detail))).toList(),
            ),
          );
        },
      ),
    );
  }
}

class GasRecommendation {
  final String title;
  final String status;
  final List<String> details;

  GasRecommendation({required this.title, required this.status, required this.details});
}
