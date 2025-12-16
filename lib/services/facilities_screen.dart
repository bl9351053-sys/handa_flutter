import 'package:flutter/material.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';
import '../services/facility_detail_screen.dart';

class FacilitiesScreen extends StatefulWidget {
  const FacilitiesScreen({super.key});

  @override
  _FacilitiesScreenState createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  Future<List<dynamic>?>? _facilitiesFuture;
  List<Map<String, dynamic>>? _facilitiesCache;

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  void _loadFacilities() {
    _facilitiesFuture = ApiService.getFacilities();
    _facilitiesFuture?.then((list) {
      if (list != null) {
        setState(() {
          _facilitiesCache = List<Map<String, dynamic>>.from(list.map((e) => Map<String, dynamic>.from(e as Map)));
        });
      }
    });
    setState(() {});
  }

  Future<void> _applyUpdatedToCache(dynamic result) async {
    if (result == null) return;
    Map<String, dynamic>? updated;
    if (result is Map && result.containsKey('data')) {
      final data = result['data'];
      if (data is Map && data.isNotEmpty) {
        updated = Map<String, dynamic>.from(data);
      }
    }
    if (updated == null && result is Map && result.isNotEmpty) {
      updated = Map<String, dynamic>.from(result);
    }
    if (updated == null) {
      final int? idFromResult = (() {
        try {
          if (result is Map && result.containsKey('id')) return result['id'] as int?;
          if (result is Map && result.containsKey('data') && result['data'] is Map && (result['data'] as Map).containsKey('id')) return (result['data']['id'] as int?);
        } catch (e) {
          return null;
        }
        return null;
      })();
      if (idFromResult != null) {
        final fetched = await ApiService.getFacility(idFromResult);
        if (fetched != null) updated = fetched;
      }
    }
    if (updated != null) {
      final idx = _facilitiesCache?.indexWhere((el) => el['id'] == updated!['id']);
      if (idx != null && idx >= 0 && _facilitiesCache != null) {
        setState(() {
          _facilitiesCache![idx] = Map<String, dynamic>.from(updated!);
        });
      }
    }
  }

  Future<void> _refresh() async {
    _loadFacilities();
    await _facilitiesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(
        title: const Text('Facilities'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result =
                  await Navigator.pushNamed(context, '/facilities/create');
              
              if (result != null) {
                _loadFacilities();
              }
            },
            tooltip: 'Create new facility',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          final content = FutureBuilder<List<dynamic>?>(
            future: _facilitiesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData ||
                  (snapshot.data?.isEmpty ?? true)) {
                return const Center(child: Text('No facilities found'));
              }

              final facilities = _facilitiesCache ?? (snapshot.data ?? []);
              if (_facilitiesCache == null && snapshot.hasData) {
                _facilitiesCache = List<Map<String, dynamic>>.from(facilities.map((e) => Map<String, dynamic>.from(e as Map)));
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child:
                    LayoutBuilder(builder: (context, innerConstraints) {
                  final isWideList = innerConstraints.maxWidth >= 900;

                  if (isWideList) {
                    final rows =
                        facilities.map<DataRow>((fRaw) {
                      final f =
                          fRaw as Map<String, dynamic>;
                      final name =
                          f['name'] ?? 'Unknown Facility';
                      final type = f['type'] ?? 'unknown';
                      final status =
                          f['status'] ?? 'unknown';

                      Color statusColor() {
                        switch (status) {
                          case 'operational':
                            return Colors.green;
                          case 'limited':
                            return Colors.orange;
                          case 'emergency':
                            return Colors.red;
                          default:
                            return Colors.grey;
                        }
                      }

                      return DataRow(
                        cells: [
                          DataCell(Text(name)),
                          DataCell(Text(type.toString())),
                          DataCell(Row(children: [
                            Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                    color: statusColor(),
                                    borderRadius:
                                        BorderRadius.circular(4))),
                            const SizedBox(width: 8),
                            Text(status.toString())
                          ])),
                          DataCell(Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.end,
                              children: [
                                TextButton(
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => FacilityDetailScreen(facility: f),
                                        ),
                                      );

                                      if (result != null) {
                                        // Apply update and refresh cache
                                        await _applyUpdatedToCache(result);
                                        _loadFacilities();
                                      }
                                    },
                                    child:
                                        const Text('View')), const SizedBox(width: 8), TextButton(style: TextButton.styleFrom(foregroundColor: Colors.red), onPressed: () async {
                                      final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete facility "${f['name'] ?? 'facility'}"? This action cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
                                      if (confirm == true) {
                                        final id = f['id'];
                                        if (id != null) {
                                          final ok = await ApiService.deleteFacility(id as int);
                                          if (ok) {
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facility deleted')));
                                            _loadFacilities();
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete facility')));
                                          }
                                        }
                                      }
                                    }, child: const Text('Delete'))
                              ]))
                        ],
                        onSelectChanged: (selected) async {
                          if (selected ?? false) {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FacilityDetailScreen(facility: f),
                              ),
                            );

                            if (result != null) {
                              await _applyUpdatedToCache(result);
                              _loadFacilities();
                            }
                          }
                        },
                      );
                    }).toList();

                    final table = DataTable(columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Type')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ], rows: rows);

                    return SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                              minWidth: innerConstraints.maxWidth),
                          child: table,
                        ),
                      ),
                    );
                  }

                
                  return ListView.separated(
                    padding: const EdgeInsets.all(8),
                    shrinkWrap: true,
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    itemCount: facilities.length,
                    itemBuilder: (context, index) {
                      final facility =
                          facilities[index] as Map<String, dynamic>;

                      final name =
                          facility['name'] ?? 'Unknown Facility';
                      final type = facility['type'] ?? 'unknown';
                      final status =
                          facility['status'] ?? 'unknown';

                      Color statusColor() {
                        switch (status) {
                          case 'operational':
                            return Colors.green;
                          case 'limited':
                            return Colors.orange;
                          case 'emergency':
                            return Colors.red;
                          default:
                            return Colors.grey;
                        }
                      }

                      return Card(
                        child: ListTile(
                          title: Text(name),
                          subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(type.toString()),
                                const SizedBox(height: 6),
                                Row(children: [
                                  Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                          color: statusColor(),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  4))),
                                  const SizedBox(width: 8),
                                  Text(status.toString())
                                ])
                              ]),
                          trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => FacilityDetailScreen(facility: facility),
                                      ),
                                    );
                                    if (result != null) {
                                      await _applyUpdatedToCache(result);
                                      _loadFacilities();
                                    }
                                  },
                                  child: const Text('View'),
                                ),
                                const SizedBox(width: 8),
                                TextButton(style: TextButton.styleFrom(foregroundColor: Colors.red), onPressed: () async {
                                  final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete facility "${facility['name'] ?? 'facility'}"? This action cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
                                  if (confirm == true) {
                                    final id = facility['id'];
                                    if (id != null) {
                                      final ok = await ApiService.deleteFacility(id as int);
                                      if (ok) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facility deleted')));
                                        _loadFacilities();
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete facility')));
                                      }
                                    }
                                  }
                                }, child: const Text('Delete')),
                                const SizedBox(width: 8),
                                const Icon(
                                    Icons.chevron_right)
                              ]),
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FacilityDetailScreen(facility: facility),
                              ),
                            );
                            if (result != null) {
                              await _applyUpdatedToCache(result);
                              _loadFacilities();
                            }
                          },
                        ),
                      );
                    },
                    separatorBuilder:
                        (context, index) => const Divider(),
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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: content,
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 +
                    MediaQuery.of(context).padding.bottom +
                    24),
            child: SizedBox(
                height:
                    MediaQuery.of(context).size.height - 120,
                child: content),
          );
        },
      ),
    );
  }
}

