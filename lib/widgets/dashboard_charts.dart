import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class EvacuationAreaBarChart extends StatelessWidget {
  final List<dynamic> areas;
  final int maxAreas; 
  const EvacuationAreaBarChart({super.key, required this.areas, this.maxAreas = 7});

  @override
  Widget build(BuildContext context) {
    final displayAreas = areas.cast<dynamic>();
    final enriched = displayAreas.map((a) {
      final current = (a['current_occupancy'] ?? 0).toDouble();
      final capacity = (a['capacity'] ?? 1).toDouble();
      final percent = (capacity <= 0) ? 0.0 : (current / capacity) * 100.0;
      return {...a, 'current': current, 'capacity': capacity, 'percent': percent};
    }).toList();
    enriched.sort((a, b) => (b['percent'] as double).compareTo(a['percent'] as double));
    final topAreas = enriched.take(maxAreas).toList();

    if (topAreas.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No evacuation area data to show')),
      );
    }

    final maxPercent = 100.0;

    final groups = <BarChartGroupData>[];

    for (var i = 0; i < topAreas.length; i++) {
      final a = topAreas[i];
   
      final percent = (a['percent'] ?? 0.0) as double;

      groups.add(BarChartGroupData(
        x: i,
        barRods: [
            BarChartRodData(
              toY: percent,
              color: percent > 90 ? Colors.red : (percent > 70 ? Colors.orange : Colors.green),
              width: topAreas.length <= 5 ? 18 : (topAreas.length <= 10 ? 12 : 8),
              borderRadius: BorderRadius.circular(4),
            ),
          ],
      ));
    }

    return SizedBox(
      height: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxPercent,
              gridData: FlGridData(show: true, drawVerticalLine: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= topAreas.length) return const SizedBox.shrink();
                      final name = topAreas[index]['name'] ?? 'Area';
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(name, style: const TextStyle(fontSize: 10)),
                      );
                    },
                  ),
                ),
              ),
              barGroups: groups,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final area = topAreas[group.x.toInt()];
                    final cur = (area['current'] ?? 0.0) as double;
                    final cap = (area['capacity'] ?? 0.0) as double;
                    final p = (area['percent'] as double).toStringAsFixed(0);
                    return BarTooltipItem('${cur.toInt()} / ${cap.toInt()}\n$p%', const TextStyle(color: Colors.white));
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FacilityStatusPieChart extends StatelessWidget {
  final List<dynamic> statusData;
  const FacilityStatusPieChart({super.key, required this.statusData});

  @override
  Widget build(BuildContext context) {
    if (statusData.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No facility status data to show')),
      );
    }

    final total = statusData.fold<int>(0, (int prev, e) => prev + (e['count'] as int? ?? 0));

    final sections = <PieChartSectionData>[];
    final colors = [Colors.green, Colors.orange, Colors.red, Colors.blue, Colors.purple];

    for (var i = 0; i < statusData.length; i++) {
      final s = statusData[i];
      final count = (s['count'] ?? 0) as int;
      if (count <= 0) continue;
      final percent = (total == 0) ? 0.0 : (count / total) * 100.0;

      sections.add(PieChartSectionData(
        value: count.toDouble(),
        title: '${percent.toStringAsFixed(0)}%',
        color: colors[i % colors.length],
        radius: 45,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ));
    }

    return SizedBox(
      height: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Facilities by Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(PieChartData(
                        sections: sections,
                        sectionsSpace: 3,
                        centerSpaceRadius: 24,
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        direction: Axis.vertical,
                        spacing: 6,
                        children: statusData.map<Widget>((s) {
                          final status = s['status'];
                          final count = s['count'];
                          final idx = statusData.indexOf(s);
                          final color = colors[idx % colors.length];
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 12, height: 12, color: color),
                              const SizedBox(width: 6),
                              Text('$status ($count)'),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class FamilyStatusPieChart extends StatelessWidget {
  final List<dynamic> statusData; 
  const FamilyStatusPieChart({super.key, required this.statusData});

  @override
  Widget build(BuildContext context) {
    if (statusData.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No family status data to show')),
      );
    }

    final total = statusData.fold<int>(0, (int prev, e) => prev + (e['count'] as int? ?? 0));
    final colors = [Colors.green, Colors.orange, Colors.red, Colors.blueGrey, Colors.teal];
    final sections = <PieChartSectionData>[];

    for (var i = 0; i < statusData.length; i++) {
      final s = statusData[i];
      final count = (s['count'] ?? 0) as int;
      if (count <= 0) continue;
      final percent = (total == 0) ? 0.0 : (count / total) * 100.0;

      sections.add(PieChartSectionData(
        value: count.toDouble(),
        title: '${percent.toStringAsFixed(0)}%',
        color: colors[i % colors.length],
        radius: 40,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      ));
    }

    return SizedBox(
      height: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Families by Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(PieChartData(
                        sections: sections,
                        sectionsSpace: 3,
                        centerSpaceRadius: 24,
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        direction: Axis.vertical,
                        spacing: 6,
                        children: statusData.map<Widget>((s) {
                          final status = s['status'];
                          final count = s['count'];
                          final idx = statusData.indexOf(s);
                          final color = colors[idx % colors.length];
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 12, height: 12, color: color),
                              const SizedBox(width: 6),
                              Text('$status ($count)'),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
