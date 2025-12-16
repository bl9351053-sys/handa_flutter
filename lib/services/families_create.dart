import 'package:flutter/material.dart';
import '../services/api.service.dart';
import '../widgets/handa_menu.dart';

class CreateFamilyPage extends StatefulWidget {
  const CreateFamilyPage({Key? key}) : super(key: key);

  @override
  _CreateFamilyPageState createState() => _CreateFamilyPageState();
}

class _Member {
  final TextEditingController nameController;
  final TextEditingController ageController;
  String gender;

  _Member({String? name, int? age, String initialGender = ''})
      : nameController = TextEditingController(text: name ?? ''),
        ageController = TextEditingController(text: age != null ? age.toString() : ''),
        gender = initialGender;

  void dispose() {
    nameController.dispose();
    ageController.dispose();
  }

  Map<String, dynamic> toJson() {
    final age = int.tryParse(ageController.text);
    return {
      'name': nameController.text.trim(),
      'age': age,
      'gender': gender.isNotEmpty ? gender : null,
    };
  }
}

class _CreateFamilyPageState extends State<CreateFamilyPage> {
  final _formKey = GlobalKey<FormState>();

  final _familyHeadNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _totalMembersController = TextEditingController();
  final _specialNeedsController = TextEditingController();
  final List<_Member> _members = [];

  int? _selectedEvacuationAreaId;
  String _status = 'evacuated';
  List<dynamic> _evacuationAreas = [];
  bool _loading = false;
  bool _loadingAreas = true;

  @override
  void initState() {
    super.initState();
    _loadEvacuationAreas();
  }

  @override
  void dispose() {
    _familyHeadNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    _totalMembersController.dispose();
    _specialNeedsController.dispose();
    for (final member in _members) member.dispose();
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

      setState(() => _loading = true);

      for (final m in _members) {
        if (m.nameController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member name cannot be empty')),
          );
          return;
        }
      }

      final totalMembersVal = int.tryParse(_totalMembersController.text) ?? (_members.isNotEmpty ? _members.length : 1);
      final body = {
        'evacuation_area_id': _selectedEvacuationAreaId,
        'family_head_name': _familyHeadNameController.text.trim(),
        'contact_number': _contactNumberController.text.trim(),
        'address': _addressController.text.trim(),
        'total_members': totalMembersVal,
        'status': _status,
        'special_needs': _specialNeedsController.text.trim(),
        'members': _members.map((m) => m.toJson()).toList(),
      };

      final result = await ApiService.createFamily(body);
      setState(() => _loading = false);

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Family created successfully!')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create family.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(title: const Text('Create Family')),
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
                      return DropdownMenuItem<int>(
                        value: area['id'],
                        child: Text(area['name'] ?? 'Unknown'),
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
                  validator: (v) => v!.isEmpty ? 'Required' : null,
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
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Family'),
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
