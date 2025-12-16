import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class EvacuationAreaDetailScreen extends StatelessWidget {
  final Map<String, dynamic> area;
  const EvacuationAreaDetailScreen({super.key, required this.area});

  @override
  Widget build(BuildContext context) {
    final families = area['families'] as List<dynamic>? ?? [];
    final capacity = (area['capacity'] as num?)?.toInt() ?? 0;
    final occupancy = (area['current_occupancy'] as num?)?.toInt() ?? 0;
    final occupancyPercent = capacity > 0 ? (occupancy / capacity) * 100 : 0.0;
    final status = area['status'] ?? 'unknown';
    Color statusColor = status == 'available'
        ? Colors.green
        : status == 'full'
            ? Colors.red
            : Colors.orange;

    final double latitude =
        double.tryParse(area['latitude'].toString()) ?? 14.5995;
    final double longitude =
        double.tryParse(area['longitude'].toString()) ?? 120.9842;

    return Scaffold(
      appBar: AppBar(title: Text(area['name'] ?? 'Evacuation Area')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(area['name'] ?? '',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Status: ',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                              color: statusColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Address: ${area['address'] ?? ''}'),
                  Text('Coordinates: $latitude, $longitude'),
                  Text('Capacity: $capacity'),
                  Text(
                      'Current Occupancy: $occupancy / $capacity (${occupancyPercent.toStringAsFixed(1)}%)'),
                  LinearProgressIndicator(
                    value: occupancyPercent / 100,
                    color: statusColor,
                    backgroundColor: Colors.grey[300],
                  ),
                  const SizedBox(height: 8),
                  Text('Available Space: ${capacity - occupancy}'),
                  if ((area['facilities'] ?? '').toString().isNotEmpty)
                    Text('Facilities: ${area['facilities']}'),
                  if ((area['contact_number'] ?? '').toString().isNotEmpty)
                    Text('Contact Number: ${area['contact_number']}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Families',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  families.isEmpty
                      ? const Text(
                          'No families currently in this evacuation area.')
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Family Name')),
                              DataColumn(label: Text('Members')),
                              DataColumn(label: Text('Contact')),
                              DataColumn(label: Text('Special Needs')),
                              DataColumn(label: Text('Checked In')),
                            ],
                            rows: families.map((f) {
                              return DataRow(cells: [
                                DataCell(Text(f['family_head_name'] ?? '')),
                                DataCell(Text(
                                    (f['total_members'] ?? 0).toString())),
                                DataCell(Text(f['contact_number'] ?? '')),
                                DataCell(
                                    Text(f['special_needs'] ?? 'None')),
                                DataCell(Text(f['checked_in_at'] ?? '')),
                              ]);
                            }).toList(),
                          ),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: SizedBox(
              height: 200,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(latitude, longitude),
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(latitude, longitude),
                        width: 60,
                        height: 60,
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 36),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
