import 'package:flutter/material.dart';
import 'package:pusher_client/pusher_client.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';
import '../services/admin_config.dart';

class FamiliesScreen extends StatefulWidget {
  const FamiliesScreen({super.key});

  @override
  State<FamiliesScreen> createState() => _FamiliesScreenState();
}

class _FamiliesScreenState extends State<FamiliesScreen> {
  Future<Map<String, dynamic>?>? _familiesPageFuture;
  int _currentPage = 1;
  final int _perPage = 15;
  bool _showDebug = false;
  PusherClient? _pusher;
  Channel? _pusherChannel;

  @override
  void initState() {
    super.initState();
    _loadFamiliesPage(_currentPage);
    _initPusher();
  }

  void _initPusher() {
    if (!AdminConfig.pusherEnabled || AdminConfig.pusherKey.isEmpty) return;
    try {
      final options = PusherOptions(cluster: AdminConfig.pusherCluster);
      _pusher = PusherClient(AdminConfig.pusherKey, options);
      _pusher!.connect();
      _pusherChannel = _pusher!.subscribe('families');
      _pusherChannel!.bind('FamilyRegistered', (_) => _loadFamiliesPage(_currentPage));
      _pusherChannel!.bind('App\\Events\\FamilyRegistered', (_) => _loadFamiliesPage(_currentPage));
    } catch (_) {}
  }

  void _loadFamiliesPage(int page) {
    _familiesPageFuture = ApiService.getFamiliesPage(page: page, perPage: _perPage);
    setState(() {});
  }

  Future<void> _refresh() async {
    _loadFamiliesPage(_currentPage);
    await _familiesPageFuture;
  }

  @override
  void dispose() {
    _pusherChannel?.unbind('FamilyRegistered');
    _pusherChannel?.unbind('App\\Events\\FamilyRegistered');
    _pusher?.unsubscribe('families');
    _pusher?.disconnect();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'evacuated':
        return Colors.redAccent;
      case 'safe':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(
        title: const Text('Families'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Family',
            onPressed: () async {
              final res = await Navigator.pushNamed(context, '/families/create');
              if (res == true) _loadFamiliesPage(_currentPage);
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _familiesPageFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;
          final families = List<Map<String, dynamic>>.from(data['data'] ?? []);
          final meta = data['meta'] ?? data;

          final current = meta['current_page'] ?? _currentPage;
          final lastPage = meta['last_page'] ?? 1;
          final total = meta['total'] ?? families.length;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: families.length,
                    itemBuilder: (context, index) {
                      final family = families[index];
                      final name = family['family_head_name'] ?? 'Unknown';
                      final status = family['status'] ?? 'unknown';
                      final members = family['total_members'] ?? 0;

                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final res = await Navigator.pushNamed(
                              context,
                              '/families/detail',
                              arguments: family,
                            );
                            if (res != null) _loadFamiliesPage(_currentPage);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        status.toUpperCase(),
                                        style: const TextStyle(color: Colors.white, fontSize: 11),
                                      ),
                                      backgroundColor: _statusColor(status),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.people, size: 18, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Text('$members members'),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                                    tooltip: 'Delete',
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Delete Family'),
                                          content: Text('Delete "$name"? This cannot be undone.'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        final ok = await ApiService.deleteFamily(family['id']);
                                        if (ok) _loadFamiliesPage(_currentPage);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total: $total'),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            onPressed: current > 1
                                ? () {
                                    _currentPage--;
                                    _loadFamiliesPage(_currentPage);
                                  }
                                : null,
                          ),
                          Text('$current / $lastPage'),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            onPressed: current < lastPage
                                ? () {
                                    _currentPage++;
                                    _loadFamiliesPage(_currentPage);
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
