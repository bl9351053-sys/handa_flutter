import 'package:flutter/material.dart';
import '../services/api.service.dart';
import '../widgets/handa_menu.dart';

class EditFamilyPage extends StatefulWidget {
  final Map<String, dynamic> family;

  const EditFamilyPage({Key? key, required this.family}) : super(key: key);

  @override
  _EditFamilyPageState createState() => _EditFamilyPageState();
}

class _EditFamilyPageState extends State<EditFamilyPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _familyHeadNameController;
  late final TextEditingController _contactNumberController;
  late final TextEditingController _addressController;
  late final TextEditingController _totalMembersController;
  late final TextEditingController _specialNeedsController;

  late int? _selectedEvacuationAreaId;
  late String _status;
  List<dynamic> _evacuationAreas = [];
  bool _loading = false;
  bool _loadingAreas = true;
  final List<_Member> _members = [];
  final List<int> _deletedMemberIds = [];

  int? _ensureIntVal(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    try {
      return int.parse(v.toString());
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _familyHeadNameController = TextEditingController(text: widget.family['family_head_name'] ?? '');
    _contactNumberController = TextEditingController(text: widget.family['contact_number'] ?? '');
    _addressController = TextEditingController(text: widget.family['address'] ?? '');
    _totalMembersController = TextEditingController(text: widget.family['total_members']?.toString() ?? '');
    _specialNeedsController = TextEditingController(text: widget.family['special_needs'] ?? '');
    _status = widget.family['status'] ?? 'evacuated';
    _selectedEvacuationAreaId = _ensureIntVal(widget.family['evacuation_area_id'] ?? widget.family['evacuation_area']?['id']);
    final rawMembers = widget.family['members'] ?? widget.family['evacuees'] ?? widget.family['evacuee_list'];
    if (rawMembers is List) {
      for (final m in rawMembers) {
        if (m is Map<String, dynamic>) {
          _members.add(_Member(
            id: m['id'] is int ? m['id'] as int : (m['id'] != null ? int.tryParse(m['id'].toString()) : null),
            name: m['name'] ?? m['full_name'] ?? '',
            age: m['age'] is int ? m['age'] as int : (m['age'] != null ? int.tryParse(m['age'].toString()) : null),
            initialGender: (m['gender'] ?? m['sex'] ?? '').toString(),
          ));
        }
      }
    }
    final existingTotal = int.tryParse(_totalMembersController.text);
    if (existingTotal == null || existingTotal < _members.length) {
      _totalMembersController.text = _members.length.toString();
    }
    _loadEvacuationAreas();
  }

  @override
  void dispose() {
    _familyHeadNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    _totalMembersController.dispose();
    _specialNeedsController.dispose();
    for (final m in _members) m.dispose();
    super.dispose();
  }

  Future<void> _loadEvacuationAreas() async {
    final areas = await ApiService.getEvacuationAreas();
    if (areas != null) {
      setState(() {
        _evacuationAreas = areas;
        _loadingAreas = false;
      });
    } else {
      setState(() => _loadingAreas = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load evacuation areas')),
      );
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedEvacuationAreaId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an evacuation area')),
        );
        return;
      }

      for (final m in _members) {
        if (m.nameController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member name cannot be empty')),
          );
          return;
        }
      }

      setState(() => _loading = true);

      final totalMembers = int.tryParse(_totalMembersController.text) ?? (widget.family['total_members'] is int ? widget.family['total_members'] as int : int.tryParse(widget.family['total_members']?.toString() ?? '') ?? 1);
      final body = {
        'evacuation_area_id': _selectedEvacuationAreaId,
        'family_head_name': _familyHeadNameController.text.trim(),
        'contact_number': _contactNumberController.text.trim(),
        'address': _addressController.text.trim(),
        'total_members': totalMembers,
        'status': _status,
        'special_needs': _specialNeedsController.text.trim(),
        'members': _members.map((m) => m.toJson()).toList(),
        if (_deletedMemberIds.isNotEmpty) 'deleted_member_ids': _deletedMemberIds,
      };

      final rawId = widget.family['id'];
      final idInt = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;
      final result = await ApiService.updateFamily(idInt, body);
      setState(() => _loading = false);

      Map<String, dynamic>? normalized;
      final r = result;
      if (r != null && r.containsKey('data') && r['data'] is Map<String, dynamic>) {
        normalized = Map<String, dynamic>.from(r['data']);
      } else if (r != null && (r.containsKey('message') || r.containsKey('errors'))) {
        final msg = (r['message'] ?? r['errors']?.toString())?.toString() ?? 'Failed to update family.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        return;
      } else if (r != null) {
        normalized = Map<String, dynamic>.from(r);
      }

      if (normalized != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Family updated successfully!')),
        );
        Navigator.pop(context, normalized);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update family.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(title: const Text('Edit Family')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (_loadingAreas)
                  const CircularProgressIndicator()
                else
                  DropdownButtonFormField<int>(
                    value: _selectedEvacuationAreaId,
                    items: _evacuationAreas.map((area) {
                      final aid = _ensureIntVal(area['id']);
                      return DropdownMenuItem<int>(
                        value: aid,
                        child: Text(area['name'] ?? area['title'] ?? 'Unknown'),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedEvacuationAreaId = value),
                    decoration: const InputDecoration(labelText: 'Evacuation Area'),
                    validator: (value) => value == null ? 'Required' : null,
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _familyHeadNameController,
                  decoration: const InputDecoration(labelText: 'Family Head Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _contactNumberController,
                  decoration: const InputDecoration(labelText: 'Contact Number'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _totalMembersController,
                  decoration: const InputDecoration(labelText: 'Total Members'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    final n = int.tryParse(v);
                    if (n == null || n < 1) return 'Enter a valid positive number';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _specialNeedsController,
                  decoration: const InputDecoration(labelText: 'Special Needs'),
                ),
                const SizedBox(height: 16),
                _buildMembersSection(),
                DropdownButtonFormField<String>(
                  value: _status,
                  items: ['evacuated', 'returned', 'pending']
                      .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                      .toList(),
                  onChanged: (val) => setState(() => _status = val!),
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Update Family'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMembersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        const Text('Family Members (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Column(
          children: _members.asMap().entries.map((entry) {
            final index = entry.key;
            final member = entry.value;
            return Padding(
              key: ValueKey(member),
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: TextFormField(
                      controller: member.nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: member.ageController,
                      decoration: const InputDecoration(labelText: 'Age'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: member.gender.isNotEmpty ? member.gender : null,
                      items: const [
                        DropdownMenuItem(value: 'male', child: Text('Male')),
                        DropdownMenuItem(value: 'female', child: Text('Female')),
                      ],
                      onChanged: (val) => setState(() => member.gender = val ?? ''),
                      decoration: const InputDecoration(labelText: 'Gender'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => setState(() {
                      if (member.id != null) _deletedMemberIds.add(member.id!);
                      member.dispose();
                      _members.removeAt(index);
                      _totalMembersController.text = _members.length.toString();
                    }),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add_circle),
            label: const Text('Add Member'),
            onPressed: () => setState(() {
              _members.add(_Member());
              _totalMembersController.text = _members.length.toString();
            }),
          ),
        ),
      ],
    );
  }
}

class _Member {
  int? id;
  final TextEditingController nameController;
  final TextEditingController ageController;
  String gender;

  _Member({this.id, String? name, int? age, String initialGender = ''})
      : nameController = TextEditingController(text: name ?? ''),
        ageController = TextEditingController(text: age != null ? age.toString() : ''),
        gender = initialGender;

  void dispose() {
    nameController.dispose();
    ageController.dispose();
  }

  Map<String, dynamic> toJson() {
    final age = int.tryParse(ageController.text);
    final body = <String, dynamic>{
      'name': nameController.text.trim(),
      'age': age,
      'gender': gender.isNotEmpty ? gender : null,
    };
    if (id != null) body['id'] = id;
    return body;
  }
}
