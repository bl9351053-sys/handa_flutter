import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ForecastLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> forecast;
  const ForecastLineChart({super.key, required this.forecast});

  List<FlSpot> _lineData(List<double?> values) {
    final spots = <FlSpot>[];
    for (var i = 0; i < values.length; i++) {
      final v = values[i] ?? double.nan;
      if (v.isNaN) continue;
      spots.add(FlSpot(i.toDouble(), v));
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) {
      return const SizedBox(height: 160, child: Center(child: Text('No forecast data')));
    }

    final dates = forecast.map((e) => e['date']?.toString() ?? '').toList();
    final actualList = forecast.map<double?>((e) => e['actual'] == null ? null : (e['actual'] as num).toDouble()).toList();
    final forecastList = forecast.map<double?>((e) => e['forecast'] == null ? null : (e['forecast'] as num).toDouble()).toList();

    final actualSpots = _lineData(actualList);
    final forecastSpots = _lineData(forecastList);

    return SizedBox(
      height: 240,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Forecast Trend', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: LineChart(LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (i, meta) {
                      final idx = i.toInt();
                      if (idx < 0 || idx >= dates.length) return const SizedBox.shrink();
                      return Transform.translate(offset: const Offset(0, 6), child: Text(dates[idx].toString(), style: const TextStyle(fontSize: 10)));
                    }, interval: 1)),
                  ),
                  lineTouchData: LineTouchData(enabled: true),
                  lineBarsData: [
                    LineChartBarData(spots: actualSpots, isCurved: true, barWidth: 2, color: Colors.green, dotData: FlDotData(show: true)),
                    LineChartBarData(spots: forecastSpots, isCurved: true, barWidth: 2, color: Colors.indigo, dotData: FlDotData(show: true), dashArray: [6, 4]),
                  ],
                )),
              )
            ],
          ),
        ),
      ),
    );
  }
}
