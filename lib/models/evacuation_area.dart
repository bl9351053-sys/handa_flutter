class EvacuationArea {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int capacity;
  final int currentOccupancy;
  final String status;
  final double? distance;
  final double? score;

  EvacuationArea({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    required this.currentOccupancy,
    required this.status,
    this.distance,
    this.score,
  });

  factory EvacuationArea.fromJson(Map<String, dynamic> json) {
    return EvacuationArea(
      id: json["id"],
      name: json["name"],
      address: json["address"],
      latitude: json["latitude"].toDouble(),
      longitude: json["longitude"].toDouble(),
      capacity: json["capacity"],
      currentOccupancy: json["current_occupancy"],
      status: json["status"],
      distance: json["distance"] != null ? json["distance"].toDouble() : null,
      score: json["score"] != null ? json["score"].toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'capacity': capacity,
      'current_occupancy': currentOccupancy,
      'status': status,
      if (distance != null) 'distance': distance,
      if (score != null) 'score': score,
    };
  }
}
