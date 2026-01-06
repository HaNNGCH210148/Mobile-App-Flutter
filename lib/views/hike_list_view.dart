import 'package:flutter/material.dart';
import '../repository/hike_repository.dart';
import '../models/hike.dart';
import 'hike_addform_view.dart';
import 'hike_detail_view.dart';

class HikeListView extends StatefulWidget {
  const HikeListView({Key? key}) : super(key: key);

  @override
  State<HikeListView> createState() => _HikeListViewState();
}

class _HikeListViewState extends State<HikeListView> {
  final HikeRepository _hikeRepository = HikeRepository();
  late Future<List<Hike>> _hikesFuture;

  @override
  void initState() {
    super.initState();
    _hikesFuture = _hikeRepository.getAllHikes();
  }

  void _refreshHikes() {
    setState(() {
      _hikesFuture = _hikeRepository.getAllHikes();
    });
  }

  void _addHike() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HikeFormView()),
    ).then((_) => _refreshHikes());
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  LinearGradient _getGradientForDifficulty(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return LinearGradient(
          colors: [Colors.green.shade100, Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Medium':
        return LinearGradient(
          colors: [Colors.orange.shade100, Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      case 'Hard':
        return LinearGradient(
          colors: [Colors.red.shade100, Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
      default:
        return LinearGradient(
          colors: [Colors.grey.shade100, Colors.white],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('My Hikes'),
        centerTitle: true,
        backgroundColor: Colors.cyan.shade600,
        elevation: 0,
      ),
      body: FutureBuilder<List<Hike>>(
        future: _hikesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final hikes = snapshot.data ?? [];
          if (hikes.isEmpty) {
            return const Center(
              child: Text('No hikes yet. Tap + to add one.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: hikes.length,
            itemBuilder: (context, index) {
              final hike = hikes[index];
              final difficultyColor = _getDifficultyColor(hike.difficulty);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HikeDetailView(hikeId: hike.id!),
                    ),
                  ).then((_) => _refreshHikes());
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: _getGradientForDifficulty(hike.difficulty),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(2, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ❤️ Name + Difficulty
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // ❤️ Heart toggle
                                IconButton(
                                  icon: Icon(
                                    hike.wishlist ? Icons.favorite : Icons.favorite_border,
                                    color: hike.wishlist ? Colors.redAccent : Colors.cyan.shade400,
                                  ),
                                  onPressed: () async {
                                    final newValue = !hike.wishlist;
                                    await _hikeRepository.toggleWishlist(hike.id!, newValue);
                                    setState(() {
                                      hike.wishlist = newValue;
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(newValue
                                            ? 'Added to Wishlist ❤️'
                                            : 'Removed from Wishlist 💔'),
                                        duration: const Duration(milliseconds: 800),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  hike.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: difficultyColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.trending_up, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    hike.difficulty,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: difficultyColor,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // 📍 Location
                        Row(
                          children: [
                            const Icon(Icons.place,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                hike.location,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.grey.shade700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),
                        const Divider(height: 1, color: Colors.grey),
                        const SizedBox(height: 8),

                        // 📏 Length + 📅 Date
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.straighten,
                                    size: 16, color: Colors.cyan.shade400),
                                const SizedBox(width: 5),
                                Text(
                                  '${hike.length.toStringAsFixed(1)} km',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 15, color: Colors.grey),
                                const SizedBox(width: 5),
                                Text(
                                  hike.date,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHike,
        backgroundColor: Colors.cyan.shade600,
        icon: const Icon(Icons.add),
        label: const Text('New Hike'),
      ),
    );
  }
}
