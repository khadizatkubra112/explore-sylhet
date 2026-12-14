import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyTripsPage extends StatefulWidget {
  const MyTripsPage({super.key});

  @override
  State<MyTripsPage> createState() => _MyTripsPageState();
}

class _MyTripsPageState extends State<MyTripsPage> {
  Future<List<Map<String, dynamic>>> getTrips() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return [];

    return await Supabase.instance.client
        .from('trip_plans')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: FutureBuilder(
        future: getTrips(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final trips = snapshot.data ?? [];

          if (trips.isEmpty) {
            return const Center(child: Text('No trips saved yet!'));
          }

          return ListView.builder(
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.luggage),
                  title: Text(trip['trip_name'] ?? ''),
                  subtitle: Text(
                    '${trip['start_date']} - ${trip['end_date']}\n'
                    'Travelers: ${trip['travelers']}',
                  ),
                  trailing: Text(trip['status'] ?? 'Planned'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
