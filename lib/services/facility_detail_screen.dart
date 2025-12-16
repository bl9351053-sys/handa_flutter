import 'package:flutter/material.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';
import 'facilities_edit_screen.dart';

class FacilityDetailScreen extends StatefulWidget {
  final Map<String, dynamic> facility;
  const FacilityDetailScreen({super.key, required this.facility});

  @override
  _FacilityDetailScreenState createState() => _FacilityDetailScreenState();
}

class _FacilityDetailScreenState extends State<FacilityDetailScreen> {
  late Map<String, dynamic> facility;

  @override
  void initState() {
    super.initState();
    facility = widget.facility;
  }

  @override
  Widget build(BuildContext context) {
    final name = facility['name'] ?? 'Unknown Facility';
    final type = facility['type'] ?? 'unknown';
    final status = facility['status'] ?? 'unknown';
    final staffCount = facility['staff_count'] ?? facility['staffCount'] ?? 0;
    final contactNumber = facility['contact_number'] ?? facility['contactNumber'] ?? '';
    final resources = facility['resources'] ?? '';
    final notes = facility['notes'] ?? '';
    final lastCheckedRaw = facility['last_checked'] ?? facility['lastChecked'];
    final createdAtRaw = facility['created_at'] ?? facility['createdAt'];
    DateTime? lastChecked;
    DateTime? createdAt;
    if (lastCheckedRaw != null) lastChecked = DateTime.tryParse(lastCheckedRaw.toString());
    if (createdAtRaw != null) createdAt = DateTime.tryParse(createdAtRaw.toString());
    final evacAreaRaw = facility['evacuation_area'] ?? facility['evacuationArea'] ?? null;
    String evacArea = 'N/A';
    if (evacAreaRaw is Map) {
      evacArea = evacAreaRaw['name'] ?? evacAreaRaw['title'] ?? evacAreaRaw['address'] ?? evacAreaRaw['id']?.toString() ?? 'N/A';
    } else if (evacAreaRaw != null) {
      evacArea = evacAreaRaw.toString();
    }

    final address = facility['address'] ?? '';
    final latitude = facility['latitude'];
    final longitude = facility['longitude'];

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditFacilityPage(facility: facility)));
              if (result != null) {
                Map<String, dynamic>? updated;
                if (result.containsKey('data')) {
                  final data = result['data'];
                  if (data is Map && data.isNotEmpty) {
                    updated = Map<String, dynamic>.from(data);
                  } else {
                    updated = await ApiService.getFacility(facility['id']);
                  }
                } else if (result.isNotEmpty) {
                  updated = Map<String, dynamic>.from(result);
                }
                if (updated != null) {
                  setState(() {
                    facility = updated!;
                  });
                  Navigator.pop(context, updated); 
                }
              }
            },
            tooltip: 'Edit Facility',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            color: Colors.redAccent,
            onPressed: () async {
              final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete facility "${facility['name'] ?? 'facility'}"? This action cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
              if (confirm == true) {
                final id = facility['id'];
                if (id != null) {
                  final ok = await ApiService.deleteFacility(id as int);
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facility deleted')));
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete facility')));
                  }
                }
              }
            },
            tooltip: 'Delete Facility',
          ),
        ],
      ),
      drawer: const HandaMenu(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)), child: Text(type.toString(), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: status == 'operational' ? Colors.green.shade100 : (status == 'limited' ? Colors.yellow.shade100 : (status == 'emergency' ? Colors.red.shade100 : Colors.grey.shade200)), borderRadius: BorderRadius.circular(12)), child: Text(status.toString(), style: TextStyle(color: status == 'operational' ? Colors.green[800] : (status == 'limited' ? Colors.yellow[800] : (status == 'emergency' ? Colors.red[800] : Colors.black54)), fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 12),

          Row(children: [
  
            Expanded(child: Card(color: Colors.grey[200], child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Staff Count', style: TextStyle(fontSize: 12, color: Colors.grey)), Text('$staffCount', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black))])))),
          ]),

          const SizedBox(height: 12),

          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Address', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(address.isNotEmpty ? address : 'Not specified')])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Coordinates', style: TextStyle(fontSize: 12, color: Colors.grey)), Text((latitude != null && longitude != null) ? '$latitude, $longitude' : 'Not specified')])),
          ]),

          const SizedBox(height: 12),

          Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Contact Number', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(contactNumber.isNotEmpty ? contactNumber : 'N/A')])), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Evacuation Area', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(evacArea)]))]),

          const SizedBox(height: 12),

          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Resources', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(resources.toString())]),
          const SizedBox(height: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Notes', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(notes.toString())]),

          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Last Checked', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(lastChecked != null ? lastChecked.toLocal().toString() : 'Never')])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Created At', style: TextStyle(fontSize: 12, color: Colors.grey)), Text(createdAt != null ? createdAt.toLocal().toString() : 'N/A')])),
          ]),
        ]),
      ),
    );
  }
}
