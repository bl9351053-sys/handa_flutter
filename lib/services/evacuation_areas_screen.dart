import 'package:flutter/material.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';

class EvacuationAreasScreen extends StatefulWidget {
  const EvacuationAreasScreen({super.key});

  @override
  _EvacuationAreasScreenState createState() => _EvacuationAreasScreenState();
}

class _EvacuationAreasScreenState extends State<EvacuationAreasScreen> {
  Future<List<dynamic>?>? _areasFuture;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  void _loadAreas() {
    _areasFuture = ApiService.getEvacuationAreas();
    setState(() {});
  }

  Future<void> _refresh() async {
    _loadAreas();
    await _areasFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(title: const Text('Evacuation Areas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final res = await Navigator.pushNamed(context, '/evacuation-areas/create');
          if (res == true) {
            _loadAreas();
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Evacuation Area',
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final content = FutureBuilder<List<dynamic>?>(
            future: _areasFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || (snapshot.data?.isEmpty ?? true)) {
                return const Center(child: Text('No evacuation areas found'));
              }

              final areas = snapshot.data!;
              return RefreshIndicator(
                onRefresh: _refresh,
                child: LayoutBuilder(builder: (context, innerConstraints) {
                  final isWideList = innerConstraints.maxWidth >= 900;
                  if (isWideList) {
                    final dataRows = areas.map<DataRow>((aRaw) {
                      final a = aRaw as Map<String, dynamic>;
                      final name = a['name'] ?? 'Unknown Area';
                      final address = a['address'] ?? '';
                      final capacity = (a['capacity'] ?? 0) as int;
                      final current = (a['current_occupancy'] ?? a['currentOccupancy'] ?? 0) as int;
                      final percent = capacity > 0 ? (current / capacity) : 0.0;
                      final status = a['status'] ?? '';
                      Color statusColor() {
                        switch (status) {
                          case 'available':
                            return Colors.green;
                          case 'full':
                            return Colors.red;
                          case 'maintenance':
                            return Colors.orange;
                          case 'closed':
                            return Colors.grey;
                          default:
                            return Colors.blueGrey;
                        }
                      }

                      return DataRow(
                        cells: [
                          DataCell(Text(name)),
                          DataCell(Container(width: 260, child: Text(address, overflow: TextOverflow.ellipsis))),
                          DataCell(Text('$capacity')),
                          DataCell(SizedBox(width: 160, child: Row(children: [Expanded(child: LinearProgressIndicator(value: percent, color: percent >= 1.0 ? Colors.red : Colors.blue, backgroundColor: Colors.grey.shade200, minHeight: 8)), const SizedBox(width: 8), Text('${(percent * 100).toStringAsFixed(0)}%')]))),
                          DataCell(Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: statusColor(), borderRadius: BorderRadius.circular(4))), const SizedBox(width: 8), Text(status.toString())])),
                          DataCell(Row(mainAxisAlignment: MainAxisAlignment.end, children: [TextButton(onPressed: () async { final res = await Navigator.pushNamed(context, '/evacuation-areas/detail', arguments: a); if (res == true) _loadAreas(); }, child: const Text('View')), const SizedBox(width: 8), TextButton(onPressed: () async { final res = await Navigator.pushNamed(context, '/evacuation-areas/edit', arguments: a); if (res == true) _loadAreas(); }, child: const Text('Edit')), const SizedBox(width: 8), TextButton(style: TextButton.styleFrom(foregroundColor: Colors.red), onPressed: () async {
                            final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete evacuation area "${a['name'] ?? 'area'}"?'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
                            if (confirm == true) {
                              final id = a['id'];
                              if (id != null) {
                                final ok = await ApiService.deleteEvacuationArea(id as int);
                                if (ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Evacuation area deleted')));
                                  _loadAreas();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete evacuation area')));
                                }
                              }
                            }
                          }, child: const Text('Delete'))])),
                        ],
                        onSelectChanged: (selected) {
                          if (selected ?? false) Navigator.pushNamed(context, '/evacuation-areas/detail', arguments: a);
                        },
                      );
                    }).toList();

                    final table = DataTable(columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Address')),
                      DataColumn(label: Text('Capacity')),
                      DataColumn(label: Text('Occupancy')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ], rows: dataRows);

                    return SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: innerConstraints.maxWidth),
                          child: table,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(8),
                    shrinkWrap: true,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: areas.length,
                    itemBuilder: (context, index) {
                      final area = areas[index] as Map<String, dynamic>;
                      final name = area['name'] ?? 'Unknown Area';
                      final address = area['address'] ?? '';
                      final capacity = (area['capacity'] ?? 0) as int;
                      final current = (area['current_occupancy'] ?? area['currentOccupancy'] ?? 0) as int;
                      final percent = capacity > 0 ? (current / capacity) : 0.0;
                      final status = area['status'] ?? '';
                      Color statusColor() {
                        switch (status) {
                          case 'available':
                            return Colors.green;
                          case 'full':
                            return Colors.red;
                          case 'maintenance':
                            return Colors.orange;
                          case 'closed':
                            return Colors.grey;
                          default:
                            return Colors.blueGrey;
                        }
                      }

                      return Card(
                        child: ListTile(
                          title: Text(name),
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (address.isNotEmpty) Text(address, style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(child: LinearProgressIndicator(value: percent, color: percent >= 1.0 ? Colors.red : Colors.blue, backgroundColor: Colors.grey.shade200, minHeight: 8)),
                              const SizedBox(width: 8),
                              Text('${(percent * 100).toStringAsFixed(0)}%'),
                            ]),
                            const SizedBox(height: 6),
                            Row(children: [Text('Capacity: $capacity'), const SizedBox(width: 10), Text('Occupancy: $current')]),
                          ]),
                          trailing: Wrap(spacing: 8, children: [TextButton(onPressed: () async { final res = await Navigator.pushNamed(context, '/evacuation-areas/detail', arguments: area); if (res == true) _loadAreas(); }, child: const Text('View')), TextButton(onPressed: () async { final res = await Navigator.pushNamed(context, '/evacuation-areas/edit', arguments: area); if (res == true) _loadAreas(); }, child: const Text('Edit')), TextButton(style: TextButton.styleFrom(foregroundColor: Colors.red), onPressed: () async {
                              final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete evacuation area "${area['name'] ?? 'area'}"?'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
                              if (confirm == true) {
                                final id = area['id'];
                                if (id != null) {
                                  final ok = await ApiService.deleteEvacuationArea(id as int);
                                  if (ok) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Evacuation area deleted')));
                                    _loadAreas();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete evacuation area')));
                                  }
                                }
                              }
                            }, child: const Text('Delete')), Container(width: 10, height: 10, decoration: BoxDecoration(color: statusColor(), borderRadius: BorderRadius.circular(4))), const SizedBox(width: 8), Icon(Icons.chevron_right)]),
                          onTap: () async { final res = await Navigator.pushNamed(context, '/evacuation-areas/detail', arguments: area); if (res == true) _loadAreas(); },
                        ),
                      );
                    },
                    separatorBuilder: (context, index) => const Divider(),
                  );
                }),
              );
            },
          );
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 260, child: HandaMenu()),
                const SizedBox(width: 16),
                Expanded(child: Padding(padding: const EdgeInsets.all(16.0), child: content)),
              ],
            );
          }
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom + 24),
            child: SizedBox(height: MediaQuery.of(context).size.height - 120, child: content),
          );
        },
      ),
    );
  }
}
