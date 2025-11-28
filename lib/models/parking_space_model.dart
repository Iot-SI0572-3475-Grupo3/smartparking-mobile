class ParkingSpaceModel {
  final String spaceId;
  final String code; // A, B, C, D
  final String status; // AVAILABLE, RESERVED, OCCUPIED, MAINTENANCE
  final String? currentReservationId;
  final DateTime? lastUpdated;

  ParkingSpaceModel({
    required this.spaceId,
    required this.code,
    required this.status,
    this.currentReservationId,
    this.lastUpdated,
  });

  factory ParkingSpaceModel.fromJson(Map<String, dynamic> json) {
    return ParkingSpaceModel(
      spaceId: json['spaceId'] ?? json['id'] ?? '',
      code: json['code'] ?? '',
      status: json['status'] ?? 'AVAILABLE',
      currentReservationId: json['currentReservationId'],
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
    );
  }

  bool get isAvailable => status == 'AVAILABLE';
  bool get isReserved => status == 'RESERVED';
  bool get isOccupied => status == 'OCCUPIED';
  bool get isMaintenance => status == 'MAINTENANCE';
}