import 'package:flutter/material.dart';
import '../widgets/handa_menu.dart';
import '../services/families_edit_screen.dart';
import '../services/api.service.dart';

class FamilyDetailScreen extends StatefulWidget {
  final Map<String, dynamic> family;
  const FamilyDetailScreen({super.key, required this.family});

  @override
  _FamilyDetailScreenState createState() => _FamilyDetailScreenState();
}

class _FamilyDetailScreenState extends State<FamilyDetailScreen> {
  late Map<String, dynamic> family;
  Map<String, dynamic>? _updatedFamilyReturn;
  bool _loadingDetails = false;
  bool _membersExpanded = true;
  Map<String, dynamic>? _selectedMember;
  int? _selectedMemberIndex;

  void _showMemberDetails(Map member) {
    try {
      _selectedMember = (member is Map<String, dynamic>) ? member : Map<String, dynamic>.from(member);
    } catch (_) {
      _selectedMember = null;
    }
    final name = member['name'] ?? member['full_name'] ?? member['fullName'] ?? 'N/A';
    final age = member['age'] ?? member['years_old'] ?? 'N/A';
    final gender = member['gender'] ?? member['sex'] ?? '';
    final relation = member['relation'] ?? member['relation_to_head'] ?? '';
    final contact = member['phone'] ?? member['contact_number'] ?? member['phone_number'] ?? '';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(name.toString()),
        content: SingleChildScrollView(
          child: ListBody(children: [
            Text('Age: ${age?.toString() ?? 'N/A'}'),
            if (gender != null && gender.toString().isNotEmpty) Text('Gender: ${gender.toString()}'),
            if (relation != null && relation.toString().isNotEmpty) Text('Relation: ${relation.toString()}'),
            if (contact != null && contact.toString().isNotEmpty) Text('Contact: ${contact.toString()}'),
            if (member.containsKey('notes')) Text('Notes: ${member['notes'] ?? ''}'),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    family = widget.family;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeFetchDetails();
    });
  }

  Future<void> _maybeFetchDetails() async {
    final membersInPayload = family['members'] is List || family['evacuees'] is List || family['family_members'] is List;
    final hasId = family['id'] != null;
    final totalMembers = (family['total_members'] ?? family['totalMembers'] ?? family['total'] ?? 0) as dynamic;
    final int totalMembersCount = totalMembers is int ? totalMembers : int.tryParse(totalMembers?.toString() ?? '0') ?? 0;
    if (!membersInPayload && hasId && totalMembersCount > 0) {
      setState(() {
        _loadingDetails = true;
      });
      try {
        final fresh = await ApiService.getFamily(family['id'] as int);
        if (fresh != null) {
          setState(() {
            family = fresh;
            _updatedFamilyReturn = fresh;
          });
        }
      } finally {
        setState(() {
          _loadingDetails = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final familyName = family['family_head_name'] ?? family['family_head'] ?? family['name'] ?? 'Unknown Family';
    final status = (family['status'] ?? 'unknown').toString();
    final members = family['total_members'] ?? family['totalMembers'] ?? 0;
    final List<dynamic> membersList = (family['members'] is List)
      ? List<dynamic>.from(family['members'])
      : (family['evacuees'] is List)
        ? List<dynamic>.from(family['evacuees'])
        : (family['family_members'] is List)
          ? List<dynamic>.from(family['family_members'])
          : [];
    final evacAreaRaw = family['evacuation_area'] ?? family['evacuationArea'] ?? family['evacuation_area_id'] ?? family['evacuationAreaId'] ?? null;
    String evacArea = 'N/A';
    if (evacAreaRaw is Map) {
      evacArea = evacAreaRaw['name'] ?? evacAreaRaw['title'] ?? evacAreaRaw['address'] ?? evacAreaRaw['id']?.toString() ?? 'N/A';
    } else if (evacAreaRaw != null) {
      evacArea = evacAreaRaw.toString();
    }
    final bool hasAnyMembers = membersList.isNotEmpty || ((members is int ? members : int.tryParse(members?.toString() ?? '0') ?? 0) > 0);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context, _updatedFamilyReturn)),
        title: Text(familyName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final res = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditFamilyPage(family: family)));
              if (res != null) {
                if (res is Map<String, dynamic>) {
                  final Map<String, dynamic> normalized;
                  if (res.containsKey('data') && res['data'] is Map<String, dynamic>) {
                    normalized = Map<String, dynamic>.from(res['data']);
                  } else {
                    normalized = Map<String, dynamic>.from(res);
                  }
                  setState(() {
                    family = normalized;
                    _updatedFamilyReturn = normalized;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Family updated')));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Family updated (no details returned)')));
                }
              }
            },
            tooltip: 'Edit Family',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            color: Colors.redAccent,
            onPressed: () async {
              final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Confirm Delete'), content: Text('Delete family "${family['family_head_name'] ?? 'this family'}"? This action cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete', style: TextStyle(color: Colors.red))) ]));
              if (confirm == true) {
                final id = family['id'];
                if (id != null) {
                  final ok = await ApiService.deleteFamily(id as int);
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Family deleted')));
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete family')));
                  }
                }
              }
            },
            tooltip: 'Delete Family',
          ),
        ],
      ),
      drawer: const HandaMenu(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  CircleAvatar(child: Text((familyName.isNotEmpty ? familyName[0] : 'F'))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(familyName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Row(children: [
                        Chip(label: Text(status), backgroundColor: status == 'evacuated' ? Colors.green[50] : status == 'returned' ? Colors.blue[50] : Colors.orange[50]),
                        const SizedBox(width: 8),
                        Text('ID: ${family['id'] ?? 'N/A'}', style: const TextStyle(fontSize: 12)),
                      ])
                    ]),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ListTile(leading: const Icon(Icons.person), title: const Text('Contact Person'), subtitle: Text(family['family_head_name'] ?? family['name'] ?? 'N/A')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.phone), title: const Text('Contact Number'), subtitle: Text(family['contact_number'] ?? family['contactNumber'] ?? 'N/A')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.home), title: const Text('Address'), subtitle: Text(family['address'] ?? 'N/A')),
              const Divider(height: 1),
                  ListTile(leading: const Icon(Icons.group), title: const Text('Total Members'), subtitle: Text('$members (${membersList.length} registered)')),
              if (membersList.isNotEmpty) const Divider(height: 1),
                  if (hasAnyMembers)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('Members', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                          Row(children: [
                            if (_loadingDetails) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () async {
                                await _maybeFetchDetails();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            )
                          ])
                        ]),
                        const SizedBox(height: 8),
                        ExpansionTile(
                          initiallyExpanded: _membersExpanded,
                          onExpansionChanged: (v) => setState(() => _membersExpanded = v),
                          title: Text('${members} total • ${membersList.length} registered'),
                          leading: const Icon(Icons.group),
                          children: [
                            if (membersList.isNotEmpty) Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                              child: Row(children: [
                                const Text('Quick select:'),
                                const SizedBox(width: 8),
                                Expanded(child: DropdownButton<int>(
                                  isExpanded: true,
                                  value: _selectedMemberIndex,
                                  hint: const Text('Select member'),
                                  items: membersList.asMap().entries.map((e) {
                                    final idx = e.key;
                                    final m = e.value;
                                    final Map mm = (m is Map) ? m : {};
                                    final nm = mm['name'] ?? mm['full_name'] ?? mm['fullName'] ?? 'N/A';
                                    return DropdownMenuItem<int>(value: idx, child: Text(nm.toString()));
                                  }).toList(),
                                  onChanged: (v) {
                                    setState(() {
                                      _selectedMemberIndex = v;
                                    });
                                    if (v != null) _showMemberDetails(membersList[v]);
                                  },
                                )),
                              ]),
                            ),
                            LayoutBuilder(builder: (ctx, constraints) {
                              if (membersList.isEmpty && members > 0) {
                                return Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(children: [
                                    Text('No member details fetched yet; total members reported is $members.'),
                                    const SizedBox(height: 8),
                                    ElevatedButton(onPressed: () => _maybeFetchDetails(), child: const Text('Load member details'))
                                  ]),
                                );
                              }
                              if (constraints.maxWidth < 600) {
                                return Column(
                                  children: membersList.map((m) {
                                    final Map mm = (m is Map) ? m : {};
                                    final name = mm['name'] ?? mm['full_name'] ?? mm['fullName'] ?? 'N/A';
                                    final age = mm['age'] ?? mm['years_old'] ?? 'N/A';
                                    final gender = mm['gender'] ?? mm['sex'] ?? '';
                                    return ListTile(
                                      title: Text(name.toString()),
                                      subtitle: Text('Age: ${age ?? 'N/A'} • ${gender?.toString() ?? ''}'),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.more_horiz),
                                        onPressed: () => _showMemberDetails(mm),
                                      ),
                                    );
                                  }).toList(),
                                );
                              }
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  columns: const [
                                    DataColumn(label: Text('Name')),
                                    DataColumn(label: Text('Age')),
                                    DataColumn(label: Text('Gender')),
                                    DataColumn(label: Text('Action')),
                                  ],
                                  rows: membersList.map((m) {
                                    final Map mm = (m is Map) ? m : {};
                                    final name = mm['name'] ?? mm['full_name'] ?? mm['fullName'] ?? 'N/A';
                                    final age = mm['age'] ?? mm['years_old'] ?? 'N/A';
                                    final gender = mm['gender'] ?? mm['sex'] ?? '';
                                    return DataRow(cells: [
                                      DataCell(Text(name.toString())),
                                      DataCell(Text(age?.toString() ?? 'N/A')),
                                      DataCell(Text(gender?.toString() ?? '')),
                                      DataCell(IconButton(icon: const Icon(Icons.visibility), onPressed: () => _showMemberDetails(mm))),
                                    ]);
                                  }).toList(),
                                ),
                              );
                            }),
                          ],
                        ),
                      ]),
                    ),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.location_on), title: const Text('Evacuation Area'), subtitle: Text(evacArea)),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.flag), title: const Text('Status'), subtitle: Text(status)),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.accessibility_new), title: const Text('Special Needs'), subtitle: Text(family['special_needs'] ?? family['specialNeeds'] ?? 'None')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.note), title: const Text('Notes'), subtitle: Text(family['notes'] ?? '')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.schedule), title: const Text('Created At'), subtitle: Text(family['created_at'] ?? family['createdAt'] ?? 'N/A')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.update), title: const Text('Updated At'), subtitle: Text(family['updated_at'] ?? family['updatedAt'] ?? 'N/A')),
            ]),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(padding: const EdgeInsets.all(8.0), child: Text('Raw data: ${family.toString()}', style: const TextStyle(fontSize: 10), overflow: TextOverflow.fade)),
          )
        ]),
      ),
    );
  }
}
