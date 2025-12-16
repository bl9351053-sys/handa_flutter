import 'evacuation_area.dart';

class Family {
  final String? id;
  final String familyHeadName;
  final String? contactNumber;
  final int totalMembers;
  final EvacuationArea? evacuationArea;
  final String? evacuationAreaName;
  final String? status;
  final DateTime? evacuatedAt;

  Family({
    this.id,
    required this.familyHeadName,
    this.contactNumber,
    required this.totalMembers,
    this.evacuationArea,
    this.evacuationAreaName,
    this.status,
    this.evacuatedAt,
  });

  factory Family.fromJson(Map<String, dynamic> json) {
    final evacRaw = json['evacuation_area'] ?? json['evacuationArea'] ?? json['evacuation_area_id'];
    EvacuationArea? evac;
    if (evacRaw != null) {
      if (evacRaw is Map) {
        evac = EvacuationArea.fromJson(Map<String, dynamic>.from(evacRaw));
      } else {
      
        evac = null;
      }
    }

    DateTime? evacuatedAt;
    try {
      final v = json['evacuated_at'];
      if (v is int) evacuatedAt = DateTime.fromMillisecondsSinceEpoch(v);
      else if (v is String) evacuatedAt = DateTime.tryParse(v);
    } catch (_) {}

    return Family(
      id: json['id']?.toString(),
      familyHeadName: json['family_head_name'] ?? json['familyHead'] ?? json['family_head'] ?? '',
      contactNumber: json['contact_number'] ?? json['contactNumber'] ?? '',
      totalMembers: (json['total_members'] ?? json['total_members_count'] ?? 0) is int ? (json['total_members'] ?? json['total_members_count'] ?? 0) : int.tryParse((json['total_members'] ?? json['total_members_count'] ?? 0).toString()) ?? 0,
      evacuationArea: evac,
      evacuationAreaName: json['evacuation_area_name'] ?? json['evacuationAreaName'] ?? '',
      status: json['status'] as String?,
      evacuatedAt: evacuatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'family_head_name': familyHeadName,
        'contact_number': contactNumber,
        'total_members': totalMembers,
        'evacuation_area': evacuationArea?.toJson(),
        'evacuation_area_name': evacuationAreaName,
        'status': status,
        'evacuated_at': evacuatedAt?.toIso8601String(),
      };
}
