class Observation {
  int? id;
  int hikeId;
  String observation;
  String time; // yyyy-MM-dd HH:mm
  String? comment;

  Observation({
    this.id,
    required this.hikeId,
    required this.observation,
    required this.time,
    this.comment,
  });

  // Convert to JSON for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hike_id': hikeId,
      'observation': observation,
      'time': time,
      'comment': comment,
    };
  }

  // Create from database map
  factory Observation.fromMap(Map<String, dynamic> map) {
    return Observation(
      id: map['id'] as int?,
      hikeId: map['hike_id'] as int,
      observation: map['observation'] as String,
      time: map['time'] as String,
      comment: map['comment'] as String?,
    );
  }

  // Create a copy with modifications
  Observation copyWith({
    int? id,
    int? hikeId,
    String? observation,
    String? time,
    String? comment,
  }) {
    return Observation(
      id: id ?? this.id,
      hikeId: hikeId ?? this.hikeId,
      observation: observation ?? this.observation,
      time: time ?? this.time,
      comment: comment ?? this.comment,
    );
  }
}
