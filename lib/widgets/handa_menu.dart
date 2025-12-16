import 'package:flutter/material.dart';
import '../services/api.service.dart';

class HandaMenu extends StatelessWidget {
  final String? currentRoute;
  const HandaMenu({super.key, this.currentRoute});

  Widget _navItem(
      BuildContext context, String label, IconData icon, String route,
      {int? badgeCount}) {
    final isActive =
        currentRoute == route || ModalRoute.of(context)?.settings.name == route;
    return InkWell(
      onTap: () {
        final scaffoldState = Scaffold.maybeOf(context);
        final drawerWasOpen = scaffoldState != null && scaffoldState.isDrawerOpen;
        if (drawerWasOpen) {
          Navigator.pop(context);
        }

        Future.microtask(() {
          if (ModalRoute.of(context)?.settings.name != route) {
            Navigator.pushReplacementNamed(context, route);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.blue.shade700.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? Colors.white : Colors.white70),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        color: isActive ? Colors.white : Colors.white70,
                        fontSize: 14))),
            if (badgeCount != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12)),
                child: Text(badgeCount.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      {'label': 'Dashboard', 'icon': Icons.dashboard, 'route': '/dashboard', 'badgeKey': null},
      {'label': 'Evacuation Areas', 'icon': Icons.flag, 'route': '/evacuation-areas', 'badgeKey': 'total_evacuation_areas'},
      {'label': 'Facilities', 'icon': Icons.local_hospital, 'route': '/facilities', 'badgeKey': 'total_facilities'},
      {'label': 'Families', 'icon': Icons.people, 'route': '/families', 'badgeKey': 'total_families'},
      
      {'label': 'Settings', 'icon': Icons.settings, 'route': '/settings', 'badgeKey': null},
    ];

    final height = MediaQuery.of(context).size.height;
    return Container(
      width: 260,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF1E40AF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6)],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FutureBuilder<Map<String, dynamic>?>(
            future: ApiService.getDashboard(),
            builder: (context, snapshot) {
              final stats = (snapshot.data ?? {})['stats'] as Map<String, dynamic>?;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.shield, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('HANDA',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                          Text('Admin Portal',
                              style: TextStyle(color: Colors.white70, fontSize: 12))
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...menuItems.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _navItem(
                          context,
                          item['label'] as String,
                          item['icon'] as IconData,
                          item['route'] as String,
                          badgeCount: item['badgeKey'] != null &&
                                  stats != null &&
                                  stats.containsKey(item['badgeKey'])
                              ? (stats[item['badgeKey']] as int?)
                              : null,
                        ),
                      )),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await ApiService.logout();
                      final scaffoldState = Scaffold.maybeOf(context);
                      final drawerWasOpen =
                          scaffoldState != null && scaffoldState.isDrawerOpen;
                      if (drawerWasOpen) Navigator.pop(context);
                      Future.microtask(
                          () => Navigator.pushReplacementNamed(context, '/login'));
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
