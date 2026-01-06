import 'package:flutter/material.dart';
import '../repository/hike_repository.dart';
import '../models/hike.dart';
import 'hike_detail_view.dart';

class WishlistView extends StatefulWidget {
  const WishlistView({Key? key}) : super(key: key);

  @override
  State<WishlistView> createState() => _WishlistViewState();
}

class _WishlistViewState extends State<WishlistView> {
  final HikeRepository _hikeRepository = HikeRepository();
  late Future<List<Hike>> _hikesFuture;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  void _loadWishlist() {
    _hikesFuture = _hikeRepository.getWishlist();
  }

  void _refreshHikes() {
    setState(() => _loadWishlist());
  }

  Future<void> _removeFromWishlist(int id) async {
    await _hikeRepository.toggleWishlist(id, false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from wishlist 💔')),
      );
      _refreshHikes();
    }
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

  String _getDifficultyEmoji(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return '🟢';
      case 'Medium':
        return '🟡';
      case 'Hard':
        return '🔴';
      default:
        return '⚪';
    }
  }

  LinearGradient _getGradient(String difficulty) {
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
        title: const Text(
          'My Wishlist ❤️',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.cyan.shade600,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshHikes(),
        child: FutureBuilder<List<Hike>>(
          future: _hikesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            final hikes = snapshot.data ?? [];
            if (hikes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border,
                        size: 90, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'No hikes in your wishlist yet',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the ❤️ icon in Hike List to add one!',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: hikes.length,
              itemBuilder: (context, index) {
                final hike = hikes[index];
                final diffColor = _getDifficultyColor(hike.difficulty);

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: _getGradient(hike.difficulty),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(2, 3),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HikeDetailView(hikeId: hike.id!),
                        ),
                      ).then((_) => _refreshHikes());
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔺 Name + Favorite + Difficulty
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.favorite,
                                        color: Colors.pinkAccent),
                                    tooltip: 'Remove from wishlist',
                                    onPressed: () =>
                                        _removeFromWishlist(hike.id!),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    hike.name,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: diffColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${_getDifficultyEmoji(hike.difficulty)} ${hike.difficulty}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: diffColor,
                                    fontSize: 13.5,
                                  ),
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
      ),
    );
  }
}
