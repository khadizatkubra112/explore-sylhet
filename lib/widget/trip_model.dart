class TripModel {
  final int? id;
  final String tripName;
  final String startDate;
  final String endDate;
  final int travelers;
  final String travelType;
  final String status;

  TripModel({
    this.id,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.travelers,
    required this.travelType,
    required this.status,
  });

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'],
      tripName: map['trip_name'] ?? '',
      startDate: map['start_date'] ?? '',
      endDate: map['end_date'] ?? '',
      travelers: map['travelers'] ?? 1,
      travelType: map['travel_type'] ?? 'Friends',
      status: map['status'] ?? 'Planned',
    );
  }
}
