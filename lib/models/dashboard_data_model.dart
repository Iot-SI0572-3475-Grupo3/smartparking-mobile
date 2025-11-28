import 'parking_space_model.dart';
import 'reservation_model.dart';
import 'time_session_model.dart';

class DashboardDataModel {
  final List<ParkingSpaceModel> parkingSpaces;
  final ReservationModel? activeReservation;
  final TimeSessionModel? activeSession;
  final List<ReservationModel> recentSessions;
  final int absenceCount;
  final bool canReserve;

  DashboardDataModel({
    required this.parkingSpaces,
    this.activeReservation,
    this.activeSession,
    required this.recentSessions,
    required this.absenceCount,
    required this.canReserve,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    return DashboardDataModel(
      parkingSpaces: (json['parkingSpaces'] as List?)
          ?.map((space) => ParkingSpaceModel.fromJson(space))
          .toList() ?? [],
      activeReservation: json['activeReservation'] != null
          ? ReservationModel.fromJson(json['activeReservation'])
          : null,
      activeSession: json['activeSession'] != null
          ? TimeSessionModel.fromJson(json['activeSession'])
          : null,
      recentSessions: (json['recentSessions'] as List?)
          ?.map((session) => ReservationModel.fromJson(session))
          .toList() ?? [],
      absenceCount: json['absenceCount'] ?? 0,
      canReserve: json['canReserve'] ?? true,
    );
  }

  bool get hasActiveReservation => activeReservation != null;
  bool get hasActiveSession => activeSession != null;

  List<ParkingSpaceModel> get availableSpaces =>
      parkingSpaces.where((space) => space.isAvailable).toList();
}