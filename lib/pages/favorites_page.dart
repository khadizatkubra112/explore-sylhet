import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> favorites = [];
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      setState(() {
        loading = true;
        errorMessage = null;
      });

      final user = supabase.auth.currentUser;

      if (user == null) {
        setState(() {
          loading = false;
          errorMessage = 'Please login first';
        });
        return;
      }

      final data = await supabase
          .from('favorites')
          .select('id, place_id, places(*)')
          .eq('user_id', user.id);

      if (!mounted) return;

      setState(() {
        favorites = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> removeFavorite(int id) async {
    try {
      await supabase.from('favorites').delete().eq('id', id);

      if (!mounted) return;

      setState(() {
        favorites.removeWhere((item) => item['id'] == id);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Removed from favourites')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        centerTitle: true,
        backgroundColor: const Color(0xFFD278E2),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(errorMessage!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadFavorites,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : favorites.isEmpty
          ? const Center(child: Text('No favourite places yet'))
          : RefreshIndicator(
              onRefresh: loadFavorites,
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final item = favorites[index];
                  final place = item['places'];

                  if (place == null) {
                    return const SizedBox();
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.place,
                        color: Colors.purple,
                        size: 30,
                      ),
                      title: Text(place['name']?.toString() ?? 'Unknown Place'),
                      subtitle: Text(place['category']?.toString() ?? ''),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () {
                          final id = (item['id'] as num).toInt();
                          removeFavorite(id);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
