import '../models/dashboard_data_model.dart';
import '../models/parking_space_model.dart';
import '../models/reservation_model.dart';
import '../models/time_session_model.dart';

class DashboardServiceMock {
  // Estado simulado (en una app real vendría del servidor)
  static bool _hasActiveReservation = false;
  static bool _hasActiveSession = false;
  static String? _reservedSpaceCode;
  static DateTime? _reservationTime;
  static String? _activeReservationId;
  static DateTime? _sessionStartTime;
  static int _absenceCount = 0;
  static List<Map<String, dynamic>> _absenceHistory = [];
  static List<Map<String, dynamic>> _absenceDetails = [];

  // 🔥 NUEVO: Lista de sesiones completadas
  static List<ReservationModel> _completedSessions = [];

  // Métodos para actualizar el estado desde otros servicios
  static void setActiveReservation(String spaceCode, DateTime startTime, String reservationId) {
    _hasActiveReservation = true;
    _hasActiveSession = false;
    _reservedSpaceCode = spaceCode;
    _reservationTime = startTime;
    _activeReservationId = reservationId;
    _sessionStartTime = null;
  }

  static void cancelActiveReservation() {
    _hasActiveReservation = false;
    _reservedSpaceCode = null;
    _reservationTime = null;
    _activeReservationId = null;
  }

  static void startActiveSession() {
    _hasActiveReservation = false;
    _hasActiveSession = true;
    _sessionStartTime = DateTime.now();
  }

  static void endActiveSession() {
    // 🔥 Guardar sesión completada en el historial
    if (_reservedSpaceCode != null && _reservationTime != null && _sessionStartTime != null) {
      // Mapear código a ID correcto
      final spaceIdMap = {
        'A': 'space-001',
        'B': 'space-002',
        'C': 'space-003',
        'D': 'space-004',
      };

      _completedSessions.insert(0, ReservationModel(
        reservationId: _activeReservationId ?? 'res-completed-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user-001',
        spaceId: spaceIdMap[_reservedSpaceCode!] ?? 'space-001',
        spaceCode: _reservedSpaceCode!,
        startTime: _sessionStartTime!,
        status: 'COMPLETED',
        createdAt: _reservationTime!,
        confirmedAt: _reservationTime!,
        completedAt: DateTime.now(),
      ));
    }

    _hasActiveSession = false;
    _reservedSpaceCode = null;
    _reservationTime = null;
    _activeReservationId = null;
    _sessionStartTime = null;
  }

  static void simulateAbsence() {
    _absenceCount++;

    // 🔥 Guardar detalles de la ausencia
    if (_reservedSpaceCode != null && _reservationTime != null) {
      _absenceDetails.add({
        'spaceCode': _reservedSpaceCode!,
        'date': DateTime.now(),
        'absenceNumber': _absenceCount,
      });

      // Mapear código a ID correcto
      final spaceIdMap = {
        'A': 'space-001',
        'B': 'space-002',
        'C': 'space-003',
        'D': 'space-004',
      };

      _completedSessions.insert(0, ReservationModel(
        reservationId: _activeReservationId ?? 'res-absence-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user-001',
        spaceId: spaceIdMap[_reservedSpaceCode!] ?? 'space-001',
        spaceCode: _reservedSpaceCode!,
        startTime: _reservationTime!,
        status: 'EXPIRED',
        createdAt: _reservationTime!,
        confirmedAt: _reservationTime!,
      ));
    }

    _hasActiveReservation = false;
    _hasActiveSession = false;
    _reservedSpaceCode = null;
    _reservationTime = null;
    _activeReservationId = null;
    _sessionStartTime = null;
  }

// 🔥 NUEVO: Obtener detalles de ausencias
  static List<Map<String, dynamic>> getAbsenceDetails() => _absenceDetails;

  static int getAbsenceCount() => _absenceCount;

  // Simular obtención de Dashboard Data
  static Future<Map<String, dynamic>> getDashboardData() async {
    await Future.delayed(Duration(milliseconds: 800));

    // Datos simulados de espacios de estacionamiento
    final mockParkingSpaces = [
      ParkingSpaceModel(
        spaceId: 'space-001',
        code: 'A',
        status: _hasActiveSession && _reservedSpaceCode == 'A'
            ? 'OCCUPIED'
            : (_hasActiveReservation && _reservedSpaceCode == 'A' ? 'RESERVED' : 'AVAILABLE'),
        lastUpdated: DateTime.now(),
      ),
      ParkingSpaceModel(
        spaceId: 'space-002',
        code: 'B',
        status: _hasActiveSession && _reservedSpaceCode == 'B'
            ? 'OCCUPIED'
            : (_hasActiveReservation && _reservedSpaceCode == 'B' ? 'RESERVED' : 'AVAILABLE'),
        lastUpdated: DateTime.now(),
      ),
      ParkingSpaceModel(
        spaceId: 'space-003',
        code: 'C',
        status: _hasActiveSession && _reservedSpaceCode == 'C'
            ? 'OCCUPIED'
            : (_hasActiveReservation && _reservedSpaceCode == 'C' ? 'RESERVED' : 'AVAILABLE'),
        lastUpdated: DateTime.now(),
      ),
      ParkingSpaceModel(
        spaceId: 'space-004',
        code: 'D',
        status: _hasActiveSession && _reservedSpaceCode == 'D'
            ? 'OCCUPIED'
            : (_hasActiveReservation && _reservedSpaceCode == 'D' ? 'RESERVED' : 'AVAILABLE'),
        lastUpdated: DateTime.now(),
      ),
    ];

    // Simulación de reserva activa
    ReservationModel? mockActiveReservation;
    if (_hasActiveReservation && !_hasActiveSession) {
      mockActiveReservation = ReservationModel(
        reservationId: _activeReservationId ?? 'res-active-001',
        userId: 'user-001',
        spaceId: 'space-${_reservedSpaceCode!.toLowerCase()}',
        spaceCode: _reservedSpaceCode!,
        startTime: _reservationTime!,
        status: 'CONFIRMED',
        createdAt: DateTime.now(),
        confirmedAt: DateTime.now(),
        arrivalWindowMinutes: 30,
      );
    }

    // Simulación de sesión activa
    TimeSessionModel? mockActiveSession;
    if (_hasActiveSession && _sessionStartTime != null) {
      mockActiveSession = TimeSessionModel(
        sessionId: 'session-001',
        userId: 'user-001',
        reservationId: _activeReservationId ?? 'res-active-001',
        spaceId: 'space-${_reservedSpaceCode!.toLowerCase()}',
        spaceCode: _reservedSpaceCode!,
        startTime: _sessionStartTime!,
        status: 'ACTIVE',
      );
    }

    // Sesiones históricas + recientes completadas
    final mockRecentSessions = [
      ..._completedSessions,
      ReservationModel(
        reservationId: 'res-past-001',
        userId: 'user-001',
        spaceId: 'space-001',
        spaceCode: 'A',
        startTime: DateTime.now().subtract(Duration(days: 1, hours: 2)),
        status: 'COMPLETED',
        createdAt: DateTime.now().subtract(Duration(days: 1, hours: 3)),
        confirmedAt: DateTime.now().subtract(Duration(days: 1, hours: 2)),
        completedAt: DateTime.now().subtract(Duration(days: 1)),
      ),
      ReservationModel(
        reservationId: 'res-past-002',
        userId: 'user-001',
        spaceId: 'space-003',
        spaceCode: 'C',
        startTime: DateTime.now().subtract(Duration(days: 2, hours: 1)),
        status: 'COMPLETED',
        createdAt: DateTime.now().subtract(Duration(days: 2, hours: 2)),
        confirmedAt: DateTime.now().subtract(Duration(days: 2, hours: 1)),
        completedAt: DateTime.now().subtract(Duration(days: 2)),
      ),
    ];

    final dashboardData = DashboardDataModel(
      parkingSpaces: mockParkingSpaces,
      activeReservation: mockActiveReservation,
      activeSession: mockActiveSession,
      recentSessions: mockRecentSessions,
      absenceCount: _absenceCount,
      canReserve: _absenceCount < 3,
    );

    return {
      'success': true,
      'data': dashboardData,
    };
  }
}