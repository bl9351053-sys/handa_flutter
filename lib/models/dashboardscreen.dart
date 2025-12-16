
class Dashboard {
  final Map<String, dynamic> stats;
  final List<dynamic> evacuationAreaData;
  final List<dynamic> facilityStatusData;
  final List<dynamic> familyStatusData;

  Dashboard({
    required this.stats,
    required this.evacuationAreaData,
    required this.facilityStatusData,
    required this.familyStatusData,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      stats: Map<String, dynamic>.from(json['stats']),
      evacuationAreaData: List<dynamic>.from(json['evacuationAreaData']),
      facilityStatusData: List<dynamic>.from(json['facilityStatusData']),
      familyStatusData: List<dynamic>.from(json['familyStatusData']),
    );
  }
}
