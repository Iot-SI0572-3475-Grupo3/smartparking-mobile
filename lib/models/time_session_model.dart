class TimeSessionModel {
  final String sessionId;
  final String userId;
  final String reservationId;
  final String spaceId;
  final String spaceCode;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? duration;
  final String status; // ACTIVE, COMPLETED

  TimeSessionModel({
    required this.sessionId,
    required this.userId,
    required this.reservationId,
    required this.spaceId,
    required this.spaceCode,
    required this.startTime,
    this.endTime,
    this.duration,
    required this.status,
  });

  factory TimeSessionModel.fromJson(Map<String, dynamic> json) {
    return TimeSessionModel(
      sessionId: json['sessionId'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      reservationId: json['reservationId'] ?? '',
      spaceId: json['spaceId'] ?? '',
      spaceCode: json['spaceCode'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'] != null
          ? Duration(seconds: json['duration'])
          : null,
      status: json['status'] ?? 'ACTIVE',
    );
  }

  bool get isActive => status == 'ACTIVE';
  bool get isCompleted => status == 'COMPLETED';

  Duration get elapsedTime {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  String get formattedElapsedTime {
    final elapsed = elapsedTime;
    final hours = elapsed.inHours.toString().padLeft(2, '0');
    final minutes = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}