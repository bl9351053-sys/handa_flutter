class DisasterUpdate {
  final String? id;
  final String? title;
  final String? description;
  final String? disasterType;
  final String? severity;
  final DateTime? issuedAt;
  final double? latitude;
  final double? longitude;
  final String? source;

  DisasterUpdate({this.id, this.title, this.description, this.disasterType, this.severity, this.issuedAt, this.latitude, this.longitude, this.source});

  factory DisasterUpdate.fromJson(Map<String, dynamic> json) {
    DateTime? issued;
    try {
      final v = json['issued_at'] ?? json['issuedAt'];
      if (v is String) issued = DateTime.tryParse(v);
      else if (v is int) issued = DateTime.fromMillisecondsSinceEpoch(v);
    } catch (_) {}
    return DisasterUpdate(
      id: json['id']?.toString(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      disasterType: json['disaster_type'] ?? json['type'] as String?,
      severity: json['severity'] as String?,
      issuedAt: issued,
      latitude: (json['latitude'] is num) ? (json['latitude'] as num).toDouble() : (json['lat'] is num) ? (json['lat'] as num).toDouble() : null,
      longitude: (json['longitude'] is num) ? (json['longitude'] as num).toDouble() : (json['lng'] is num) ? (json['lng'] as num).toDouble() : null,
      source: json['source'] as String?,
    );
  }
}
