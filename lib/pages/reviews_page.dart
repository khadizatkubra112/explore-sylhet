import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key});

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final supabase = Supabase.instance.client;
  final commentController = TextEditingController();

  List<Map<String, dynamic>> places = [];
  List<Map<String, dynamic>> reviews = [];

  int? selectedPlace;
  int rating = 5;
  int? editingId;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final p = await supabase.from('places').select();

      final r = await supabase
          .from('reviews')
          .select(
            '*, places(name), profiles!reviews_user_id_profiles_fkey(full_name)',
          )
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        places = List<Map<String, dynamic>>.from(p);
        reviews = List<Map<String, dynamic>>.from(r);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> saveReview() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    if (selectedPlace == null || commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a place and write a review')),
      );
      return;
    }

    try {
      final data = {
        'user_id': user.id,
        'place_id': selectedPlace,
        'rating': rating,
        'comment': commentController.text.trim(),
      };

      if (editingId == null) {
        await supabase.from('reviews').insert(data);
      } else {
        await supabase
            .from('reviews')
            .update({
              'rating': rating,
              'comment': commentController.text.trim(),
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', editingId!)
            .eq('user_id', user.id);
      }

      commentController.clear();

      setState(() {
        editingId = null;
        rating = 5;
        selectedPlace = null;
      });

      await loadData();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void editReview(Map<String, dynamic> review) {
    setState(() {
      editingId = (review['id'] as num).toInt();
      selectedPlace = (review['place_id'] as num).toInt();
      rating = (review['rating'] as num).toInt();
      commentController.text = review['comment']?.toString() ?? '';
    });
  }

  Future<void> deleteReview(int id) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase
          .from('reviews')
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);

      await loadData();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews & Ratings'),
        backgroundColor: const Color(0xFFD278E2),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Share Your Experience',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  DropdownButtonFormField<int>(
                    initialValue: selectedPlace,
                    decoration: const InputDecoration(
                      labelText: 'Select Place',
                      border: OutlineInputBorder(),
                    ),
                    items: places.map((place) {
                      return DropdownMenuItem<int>(
                        value: (place['id'] as num).toInt(),
                        child: Text(place['name'].toString()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedPlace = value);
                    },
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Your Rating',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  Row(
                    children: List.generate(5, (index) {
                      return IconButton(
                        onPressed: () {
                          setState(() => rating = index + 1);
                        },
                        icon: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                          size: 30,
                        ),
                      );
                    }),
                  ),

                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Write your experience...',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveReview,
                      child: Text(
                        editingId == null ? 'Submit Review' : 'Update Review',
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'All Reviews',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (reviews.isEmpty) const Text('No reviews yet.'),

                  ...reviews.map((review) {
                    final isOwner = review['user_id'] == userId;
                    final place = review['places'];
                    final profile = review['profiles'];

                    final reviewRating = (review['rating'] as num).toInt();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place?['name']?.toString() ?? 'Unknown Place',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),

                            Text(
                              profile?['full_name']?.toString() ?? 'User',
                              style: const TextStyle(color: Colors.grey),
                            ),

                            Row(
                              children: List.generate(
                                5,
                                (index) => Icon(
                                  index < reviewRating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(review['comment']?.toString() ?? ''),

                            if (isOwner)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () => editReview(review),
                                    child: const Text('Edit'),
                                  ),
                                  TextButton(
                                    onPressed: () => deleteReview(
                                      (review['id'] as num).toInt(),
                                    ),
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
