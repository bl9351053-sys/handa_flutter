import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/handa_menu.dart';
import '../services/api.service.dart';

class EvacuationAreaCreateScreen extends StatefulWidget {
  const EvacuationAreaCreateScreen({super.key});

  @override
  _EvacuationAreaCreateScreenState createState() =>
      _EvacuationAreaCreateScreenState();
}

class _EvacuationAreaCreateScreenState
    extends State<EvacuationAreaCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _capacityController = TextEditingController(text: '0');
  final _currentOccupancyController = TextEditingController(text: '0');
  final _facilitiesController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactNumberController = TextEditingController();

  String _status = 'available';
  bool _loading = false;

  LatLng? _selectedPoint; // Stores map selection
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _capacityController.dispose();
    _currentOccupancyController.dispose();
    _facilitiesController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final body = {
      'name': _nameController.text.trim(),
      'address': _addressController.text.trim(),
      'latitude': _latitudeController.text.trim(),
      'longitude': _longitudeController.text.trim(),
      'capacity': int.tryParse(_capacityController.text) ?? 0,
      'current_occupancy': int.tryParse(_currentOccupancyController.text) ?? 0,
      'status': _status,
      'facilities': _facilitiesController.text.trim(),
      'contact_person': _contactPersonController.text.trim(),
      'contact_number': _contactNumberController.text.trim(),
    };

    final resp = await ApiService.createEvacuationArea(body);
    setState(() => _loading = false);

    if (resp != null && resp['data'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Evacuation area created')));
      Navigator.pop(context, true);
    } else {
      final message = resp != null && resp['message'] != null
          ? resp['message']
          : 'Failed to create evacuation area';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message.toString())));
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
      appBar: AppBar(title: const Text('Create Evacuation Area')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Name is required' : null),
            const SizedBox(height: 8),

            TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
                maxLines: 3),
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
                  initialCenter: LatLng(16.930, 121.770), // Cauayan Isabela area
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

            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                  child: TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'Capacity'),
                keyboardType: TextInputType.number,
              )),
              const SizedBox(width: 8),
              Expanded(
                  child: TextFormField(
                controller: _currentOccupancyController,
                decoration:
                    const InputDecoration(labelText: 'Current Occupancy'),
                keyboardType: TextInputType.number,
              )),
            ]),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: _status,
              items: const [
                DropdownMenuItem(child: Text('Available'), value: 'available'),
                DropdownMenuItem(child: Text('Full'), value: 'full'),
                DropdownMenuItem(child: Text('Closed'), value: 'closed'),
                DropdownMenuItem(child: Text('Maintenance'), value: 'maintenance'),
              ],
              onChanged: (s) => setState(() => _status = s ?? 'available'),
              decoration: const InputDecoration(labelText: 'Status'),
            ),

            const SizedBox(height: 8),
            TextFormField(
                controller: _facilitiesController,
                decoration: const InputDecoration(labelText: 'Facilities'),
                maxLines: 2),

            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: TextFormField(
                      controller: _contactPersonController,
                      decoration:
                          const InputDecoration(labelText: 'Contact Person'))),
              const SizedBox(width: 8),
              Expanded(
                  child: TextFormField(
                      controller: _contactNumberController,
                      decoration:
                          const InputDecoration(labelText: 'Contact Number'))),
            ]),

            const SizedBox(height: 16),

            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel')),
              const SizedBox(width: 8),
              ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ))
                      : const Text('Create'))
            ]),
          ]),
        ),
      ),
    );
  }
}
