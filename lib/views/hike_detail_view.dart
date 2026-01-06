import 'package:flutter/material.dart';
import '../models/hike.dart';
import '../models/observation.dart';
import '../repository/hike_repository.dart';
import '../repository/obser_repository.dart';
import 'hike_addform_view.dart';
import 'observation_addform_view.dart';

class HikeDetailView extends StatefulWidget {
  final int hikeId;

  const HikeDetailView({Key? key, required this.hikeId}) : super(key: key);

  @override
  State<HikeDetailView> createState() => _HikeDetailViewState();
}

class _HikeDetailViewState extends State<HikeDetailView> {
  final HikeRepository _hikeRepository = HikeRepository();
  final ObserRepository _observationRepository = ObserRepository();

  Hike? _hike;
  List<Observation> _observations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHikeDetails();
  }

  Future<void> _loadHikeDetails() async {
    try {
      final hike = await _hikeRepository.getHikeById(widget.hikeId);
      final observations =
      await _observationRepository.getObservationsByHikeId(widget.hikeId);
      if (mounted) {
        setState(() {
          _hike = hike;
          _observations = observations;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading hike: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteHike() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Hike'),
        content: const Text(
            'Are you sure you want to delete this hike and all its observations?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _observationRepository.deleteObservationsByHikeId(widget.hikeId);
      await _hikeRepository.deleteHike(widget.hikeId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hike deleted successfully')),
        );
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _deleteObservation(int observationId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Observation'),
        content: const Text('Are you sure you want to delete this observation?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _observationRepository.deleteObservation(observationId);
      _loadHikeDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hike == null) {
      return const Scaffold(
        body: Center(child: Text('Hike not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(_hike!.name),
        centerTitle: true,
        backgroundColor: Colors.cyan.shade600,
        elevation: 0,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: _deleteHike,
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ObservationFormView(hikeId: widget.hikeId),
            ),
          ).then((value) {
            if (value == true) _loadHikeDetails();
          });
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Observation'),
        backgroundColor: Colors.cyan.shade600,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🟩 Summary Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.cyan.shade50, Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.hiking,
                            color: Colors.cyan, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          _hike!.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _detailTile(Icons.place, 'Location', _hike!.location),
                    _detailTile(Icons.calendar_today, 'Date', _hike!.date),
                    _detailTile(Icons.straighten, 'Length',
                        '${_hike!.length.toStringAsFixed(1)} km'),
                    _detailTile(Icons.trending_up, 'Difficulty',
                        _hike!.difficulty),
                    _detailTile(Icons.local_parking, 'Parking',
                        _hike!.parking ? 'Yes' : 'No'),
                    if (_hike!.description != null)
                      _detailTile(Icons.notes, 'Description',
                          _hike!.description ?? '-'),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => HikeFormView(hike: _hike)),
                          ).then((value) {
                            if (value == true) _loadHikeDetails();
                          });
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text("Edit Hike"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.cyan.shade700,
                          side: BorderSide(color: Colors.cyan.shade400),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 🟩 Observations
            const Text(
              'Observations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            _observations.isEmpty
                ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.visibility_off,
                      color: Colors.grey.shade400, size: 80),
                  const SizedBox(height: 12),
                  Text(
                    'No observations yet',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
                : AnimatedList(
              key: GlobalKey<AnimatedListState>(),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              initialItemCount: _observations.length,
              itemBuilder: (context, index, animation) {
                final obs = _observations[index];
                return ScaleTransition(
                  scale: animation,
                  child: Card(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                    child: ListTile(
                      leading: const Icon(Icons.visibility,
                          color: Colors.cyan),
                      title: Text(
                        obs.observation,
                        style:
                        const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('🕒 ${obs.time}',
                              style: const TextStyle(fontSize: 13)),
                          if (obs.comment != null)
                            Text('💬 ${obs.comment!}',
                                style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Text('Edit'),
                            onTap: () {
                              Future.delayed(
                                Duration.zero,
                                    () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ObservationFormView(
                                          hikeId: widget.hikeId,
                                          observation: obs,
                                        ),
                                  ),
                                ).then((value) {
                                  if (value == true) _loadHikeDetails();
                                }),
                              );
                            },
                          ),
                          PopupMenuItem(
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                            onTap: () => _deleteObservation(obs.id!),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyan.shade400, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14.5),
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                        fontWeight: FontWeight.normal,
                        color: Colors.black87,
                        fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
