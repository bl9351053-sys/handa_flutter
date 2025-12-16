import 'package:flutter/material.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/dashboard_stats.dart';
import '../services/api.service.dart';
import '../widgets/handa_menu.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? dashboardData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() => isLoading = true);

    final token = await ApiService.getToken();
    if (token == null) {
      // Not logged in, go to login
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final response = await ApiService.getDashboard();
    if (response != null) {
      setState(() {
        dashboardData = response;
        isLoading = false;
      });
    } else {
      // Token might be invalid, logout
      await ApiService.logout();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
Widget build(BuildContext context) {
  if (isLoading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  if (dashboardData == null) {
    Future.microtask(() => Navigator.pushReplacementNamed(context, '/login'));
    return const SizedBox.shrink();
  }

  final stats = dashboardData!['stats'] ?? {};
  final evacuationAreaData = dashboardData!['evacuationAreaData'] ?? [];
  final facilityStatusData = dashboardData!['facilityStatusData'] ?? [];
  final familyStatusData = dashboardData!['familyStatusData'] ?? [];

  return Scaffold(
    drawer: const HandaMenu(),
    appBar: AppBar(
      title: const Text("Dashboard"),
      actions: [IconButton(onPressed: logout, icon: const Icon(Icons.logout))],
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Stats", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            DashboardStatsGrid(stats: stats),

            const SizedBox(height: 20),

            EvacuationAreaBarChart(areas: evacuationAreaData, maxAreas: 7),
            const SizedBox(height: 12),
            FacilityStatusPieChart(statusData: facilityStatusData),
            const SizedBox(height: 12),
            FamilyStatusPieChart(statusData: familyStatusData),
          ],
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 260, child: HandaMenu()),
              const SizedBox(width: 20),
              Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: content)),
            ],
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).padding.bottom + 24),
          child: content);
      },
    ),
  );
}

}