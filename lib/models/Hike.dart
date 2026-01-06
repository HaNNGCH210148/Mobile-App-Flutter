import '../Database/Database_Helper.dart';

class Hike {
  int? id;
  String name;
  String location;
  String date; // yyyy-MM-dd
  bool parking;
  double length;
  String difficulty; // Easy, Medium, Hard
  String? description;
  bool wishlist;


  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parking,
    required this.length,
    required this.difficulty,
    this.description,
    this.wishlist = false,
  });

  // Convert to JSON for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
      'parking': parking ? 1 : 0,
      'length': length,
      'difficulty': difficulty,
      'description': description,
      '${DatabaseHelper.colHikeWishlist}': wishlist ? 1 : 0,

    };
  }

  // Create from database map
  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      id: map['id'] as int?,
      name: map['name'] as String,
      location: map['location'] as String,
      date: map['date'] as String,
      parking: (map['parking'] as int) == 1,
      length: (map['length'] as num).toDouble(),
      difficulty: map['difficulty'] as String,
      description: map['description'] as String?,
      wishlist: map[DatabaseHelper.colHikeWishlist] == 1,

    );
  }

  // Create a copy with modifications
  Hike copyWith({
    int? id,
    String? name,
    String? location,
    String? date,
    bool? parking,
    double? length,
    String? difficulty,
    String? description,
  }) {
    return Hike(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      date: date ?? this.date,
      parking: parking ?? this.parking,
      length: length ?? this.length,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description
    );
  }
}
