import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';

class EditFacilityPage extends StatefulWidget {
  final Map<String, dynamic> facility;

  const EditFacilityPage({Key? key, required this.facility}) : super(key: key);

  @override
  _EditFacilityPageState createState() => _EditFacilityPageState();
}

class _EditFacilityPageState extends State<EditFacilityPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _addressController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _staffCountController;
  late final TextEditingController _resourcesController;
  late final TextEditingController _contactController;
  late final TextEditingController _notesController;

  late String _status;
  LatLng? _selectedPoint;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.facility['name'] ?? '');
    _typeController = TextEditingController(text: widget.facility['type'] ?? '');
    _addressController = TextEditingController(text: widget.facility['address'] ?? '');
    _latitudeController = TextEditingController(text: widget.facility['latitude']?.toString() ?? '');
    _longitudeController = TextEditingController(text: widget.facility['longitude']?.toString() ?? '');
    _staffCountController = TextEditingController(text: widget.facility['staff_count']?.toString() ?? '');
    _resourcesController = TextEditingController(text: widget.facility['resources'] ?? '');
    _contactController = TextEditingController(text: widget.facility['contact_number'] ?? '');
    _notesController = TextEditingController(text: widget.facility['notes'] ?? '');
    _status = widget.facility['status'] ?? 'operational';

    if (widget.facility['latitude'] != null && widget.facility['longitude'] != null) {
      double? lat = double.tryParse(widget.facility['latitude'].toString());
      double? lng = double.tryParse(widget.facility['longitude'].toString());
      if (lat != null && lng != null) {
        _selectedPoint = LatLng(lat, lng);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _staffCountController.dispose();
    _resourcesController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final body = {
        'name': _nameController.text,
        'type': _typeController.text,
        'address': _addressController.text,
        'latitude': _latitudeController.text.isNotEmpty
            ? double.tryParse(_latitudeController.text)
            : null,
        'longitude': _longitudeController.text.isNotEmpty
            ? double.tryParse(_longitudeController.text)
            : null,
        'status': _status,
        'staff_count': int.tryParse(_staffCountController.text) ?? 0,
        'resources': _resourcesController.text,
        'contact_number': _contactController.text,
        'notes': _notesController.text,
      };

      final result = await ApiService.updateFacility(widget.facility['id'], body);
      if (result != null) {
        if (result.containsKey('error') || (result.containsKey('message') && (result['message'] as String).toLowerCase().contains('failed'))) {
          final msg = result['error'] ?? result['message'] ?? 'Failed to update facility.';
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString())));
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Facility updated successfully!')),
        );
        Map<String, dynamic>? updated;
        if (result.containsKey('data')) {
          final data = result['data'];
          if (data is Map && data.isNotEmpty) {
            updated = Map<String, dynamic>.from(data);
          } else {
            updated = await ApiService.getFacility(widget.facility['id']);
          }
        } else if (result.isNotEmpty) {
          updated = Map<String, dynamic>.from(result);
        }
        Navigator.pop(context, updated);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update facility.')),
        );
      }
    }
  }

  void _onMapTap(TapPosition tapPos, LatLng latlng) {
    setState(() {
      _selectedPoint = latlng;
      _latitudeController.text = latlng.latitude.toStringAsFixed(6);
      _longitudeController.text = latlng.longitude.toStringAsFixed(6);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HandaMenu(),
      appBar: AppBar(title: const Text('Edit Facility')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(labelText: 'Type'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                const Text(
                  "Location (Tap on map)",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 300,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selectedPoint ?? LatLng(16.930, 121.770),
                      initialZoom: 12,
                      onTap: _onMapTap,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: 'com.example.app',
                      ),
                      if (_selectedPoint != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              width: 40,
                              height: 40,
                              point: _selectedPoint!,
                              child: const Icon(
                                Icons.location_pin,
                                size: 40,
                                color: Colors.red,
                              ),
                            )
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: TextFormField(
                          controller: _latitudeController,
                          decoration:
                              const InputDecoration(labelText: 'Latitude'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextFormField(
                          controller: _longitudeController,
                          decoration:
                              const InputDecoration(labelText: 'Longitude'))),
                ]),
                TextFormField(
                  controller: _staffCountController,
                  decoration: const InputDecoration(labelText: 'Staff Count'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _resourcesController,
                  decoration: const InputDecoration(labelText: 'Resources'),
                ),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(labelText: 'Contact Number'),
                ),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                DropdownButtonFormField<String>(
                  value: _status,
                  items: ['operational', 'limited', 'offline', 'emergency']
                      .map(
                        (status) =>
                            DropdownMenuItem(value: status, child: Text(status)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _status = val!),
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Update Facility'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
