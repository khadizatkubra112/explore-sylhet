import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TripPlannerPage extends StatefulWidget {
  const TripPlannerPage({super.key});

  @override
  State<TripPlannerPage> createState() => _TripPlannerPageState();
}

class _TripPlannerPageState extends State<TripPlannerPage> {
  final db = Supabase.instance.client;

  final nameController = TextEditingController();
  final travelersController = TextEditingController(text: '1');

  DateTime? startDate;
  DateTime? endDate;

  String travelType = 'Friends';

  List<Map<String, dynamic>> places = [];
  Set<String> selectedPlaces = {};
  Map<String, int> daySchedule = {};

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPlaces();
  }

  Future<void> loadPlaces() async {
    try {
      final data = await db.from('places').select('id,name,category,location');

      setState(() {
        places = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      debugPrint('Place loading error: $e');
    }
  }

  Future<void> pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        if (isStart) {
          startDate = date;
          if (endDate != null && endDate!.isBefore(date)) {
            endDate = null;
          }
        } else {
          endDate = date;
        }
      });
    }
  }

  int get totalDays {
    if (startDate == null || endDate == null) return 1;
    return endDate!.difference(startDate!).inDays + 1;
  }

  Future<void> saveTrip() async {
    if (nameController.text.trim().isEmpty ||
        startDate == null ||
        endDate == null ||
        selectedPlaces.isEmpty ||
        endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fill all information and select destinations'),
        ),
      );
      return;
    }

    try {
      final user = db.auth.currentUser;

      if (user == null) {
        throw Exception('Please login first');
      }

      await db.from('trip_plans').insert({
        'user_id': user.id,
        'trip_name': nameController.text.trim(),
        'start_date': startDate!.toIso8601String().split('T')[0],
        'end_date': endDate!.toIso8601String().split('T')[0],
        'travelers': int.tryParse(travelersController.text) ?? 1,
        'travel_type': travelType,
        'selected_place_ids': selectedPlaces.toList(),
        'day_schedule': daySchedule.map((key, value) => MapEntry(key, value)),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Trip saved successfully!')));

      nameController.clear();
      travelersController.text = '1';

      setState(() {
        startDate = null;
        endDate = null;
        selectedPlaces.clear();
        daySchedule.clear();
        travelType = 'Friends';
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    travelersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan Your Trip'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Trip Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            OutlinedButton(
              onPressed: () => pickDate(true),
              child: Text(
                startDate == null
                    ? 'Select Start Date'
                    : 'Start: ${startDate!.toString().split(' ')[0]}',
              ),
            ),

            OutlinedButton(
              onPressed: () => pickDate(false),
              child: Text(
                endDate == null
                    ? 'Select End Date'
                    : 'End: ${endDate!.toString().split(' ')[0]}',
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: travelersController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of Travelers',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: travelType,
              decoration: const InputDecoration(
                labelText: 'Travel Type',
                border: OutlineInputBorder(),
              ),
              items: ['Family', 'Friends', 'Solo']
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => travelType = value);
                }
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'Select Destinations',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (places.isEmpty)
              const Text('No destinations found')
            else
              ...places.map((place) {
                final id = place['id'].toString();
                final selected = selectedPlaces.contains(id);

                return Card(
                  child: Column(
                    children: [
                      CheckboxListTile(
                        title: Text(place['name'] ?? 'Unknown Place'),
                        subtitle: Text(
                          '${place['category'] ?? ''} • ${place['location'] ?? ''}',
                        ),
                        value: selected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              selectedPlaces.add(id);
                              daySchedule[id] = 1;
                            } else {
                              selectedPlaces.remove(id);
                              daySchedule.remove(id);
                            }
                          });
                        },
                      ),

                      if (selected)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: DropdownButtonFormField<int>(
                            initialValue: daySchedule[id] ?? 1,
                            decoration: const InputDecoration(
                              labelText: 'Visit on',
                              border: OutlineInputBorder(),
                            ),
                            items: List.generate(
                              totalDays,
                              (index) => DropdownMenuItem(
                                value: index + 1,
                                child: Text('Day ${index + 1}'),
                              ),
                            ),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => daySchedule[id] = value);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 20),

            Text(
              'Selected Destinations: ${selectedPlaces.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTrip,
                child: const Text('Save Trip'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
