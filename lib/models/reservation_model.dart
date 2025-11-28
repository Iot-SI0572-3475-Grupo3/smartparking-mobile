class ReservationModel {
  final String reservationId;
  final String userId;
  final String spaceId;
  final String spaceCode;
  final DateTime startTime;
  final String status; // PENDING, CONFIRMED, ACTIVE, COMPLETED, CANCELLED, EXPIRED
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final int? arrivalWindowMinutes; // 30 minutos para llegar

  ReservationModel({
    required this.reservationId,
    required this.userId,
    required this.spaceId,
    required this.spaceCode,
    required this.startTime,
    required this.status,
    this.confirmedAt,
    this.completedAt,
    required this.createdAt,
    this.arrivalWindowMinutes = 30,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      reservationId: json['reservationId'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      spaceId: json['spaceId'] ?? '',
      spaceCode: json['spaceCode'] ?? json['space']?['code'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      status: json['status'] ?? 'PENDING',
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.parse(json['confirmedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      arrivalWindowMinutes: json['arrivalWindowMinutes'] ?? 30,
    );
  }

  bool get isPending => status == 'PENDING';
  bool get isConfirmed => status == 'CONFIRMED';
  bool get isActive => status == 'ACTIVE';
  bool get isCompleted => status == 'COMPLETED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isExpired => status == 'EXPIRED';

  DateTime get arrivalDeadline => startTime.add(Duration(minutes: arrivalWindowMinutes ?? 30));

  Duration get remainingTime {
    final now = DateTime.now();
    if (now.isAfter(arrivalDeadline)) return Duration.zero;
    return arrivalDeadline.difference(now);
  }
}