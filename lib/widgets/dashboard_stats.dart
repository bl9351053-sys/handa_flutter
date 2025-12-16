import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final double? percent; 
  final Color color;

  const StatCard({super.key, required this.icon, required this.title, required this.value, this.percent, this.color = Colors.blue});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), overflow: TextOverflow.ellipsis, maxLines: 1),
                      const SizedBox(height: 4),
                      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis, maxLines: 1),
                    ],
                  ),
                ),
              ],
            ),
            if (percent != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: percent, backgroundColor: color.withOpacity(0.12), color: color, minHeight: 8),
              const SizedBox(height: 6),
              Text('${(percent! * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ],
        ),
      ),
    );
  }
}

class DashboardStatsGrid extends StatelessWidget {
  final Map<String, dynamic> stats;
  const DashboardStatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final totalEvacAreas = (stats['total_evacuation_areas'] ?? 0) as int;
    final availableEvacAreas = (stats['available_evacuation_areas'] ?? 0) as int;
    final totalFacilities = (stats['total_facilities'] ?? 0) as int;
    final operationalFacilities = (stats['operational_facilities'] ?? 0) as int;

    final evacPercent = totalEvacAreas > 0 ? (availableEvacAreas / totalEvacAreas) : 0.0;
    final facilitiesPercent = totalFacilities > 0 ? (operationalFacilities / totalFacilities) : 0.0;

    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 800 ? 4 : 2;
      final spacing = 12.0;
      final totalSpacing = spacing * (columns - 1);
      final cardWidth = (constraints.maxWidth - totalSpacing) / columns;

      final cardList = [
        StatCard(icon: Icons.people, title: 'Total Members Evacuated', value: '${stats['total_members'] ?? 0}', color: Colors.indigo),
        StatCard(icon: Icons.family_restroom, title: 'Total Families Evacuated', value: '${stats['total_families'] ?? 0}', color: Colors.teal),
        StatCard(icon: Icons.location_city, title: 'Evacuation Areas', value: '$totalEvacAreas', percent: evacPercent, color: Colors.deepOrange),
        StatCard(icon: Icons.check_circle, title: 'Available Areas', value: '$availableEvacAreas', percent: evacPercent, color: Colors.orange),
        StatCard(icon: Icons.apartment, title: 'Total Facilities', value: '$totalFacilities', color: Colors.blueGrey),
        StatCard(icon: Icons.engineering, title: 'Operational Facilities', value: '$operationalFacilities', percent: facilitiesPercent, color: Colors.green),
      ];

      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: cardList.map((card) => SizedBox(width: cardWidth, child: card)).toList(),
      );
    });
  }
}
