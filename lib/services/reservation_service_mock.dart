import '../models/reservation_model.dart';
import 'dashboard_service_mock.dart';

class ReservationServiceMock {
  // Crear reserva simulada
  static Future<Map<String, dynamic>> createReservation({
    required String spaceId,
    required DateTime startTime,
  }) async {
    await Future.delayed(Duration(seconds: 1));

    // Extraer código del espacio: space-001 → A, space-002 → B, etc.
    final spaceMap = {
      'space-001': 'A',
      'space-002': 'B',
      'space-003': 'C',
      'space-004': 'D',
    };
    String spaceCode = spaceMap[spaceId] ?? spaceId.split('-').last.toUpperCase();
    final reservationId = 'res-new-${DateTime.now().millisecondsSinceEpoch}';

    final newReservation = ReservationModel(
      reservationId: reservationId,
      userId: 'user-001',
      spaceId: spaceId,
      spaceCode: spaceCode,
      startTime: startTime,
      status: 'CONFIRMED',
      createdAt: DateTime.now(),
      confirmedAt: DateTime.now(),
      arrivalWindowMinutes: 30,
    );

    DashboardServiceMock.setActiveReservation(spaceCode, startTime, reservationId);

    return {
      'success': true,
      'data': newReservation,
      'message': 'Reserva creada exitosamente',
    };
  }

  // Cancelar reserva simulada
  static Future<Map<String, dynamic>> cancelReservation({
    required String reservationId,
  }) async {
    await Future.delayed(Duration(seconds: 1));
    DashboardServiceMock.cancelActiveReservation();

    return {
      'success': true,
      'message': 'Reserva cancelada exitosamente',
    };
  }

  // 🔥 Simular llegada al estacionamiento
  static Future<Map<String, dynamic>> simulateArrival() async {
    await Future.delayed(Duration(milliseconds: 500));
    DashboardServiceMock.startActiveSession();

    return {
      'success': true,
      'message': 'Sesión iniciada - Carro estacionado',
    };
  }

  // 🔥 NUEVO: Simular salida del estacionamiento
  static Future<Map<String, dynamic>> simulateExit() async {
    await Future.delayed(Duration(milliseconds: 500));
    DashboardServiceMock.endActiveSession();

    return {
      'success': true,
      'message': 'Sesión finalizada - Carro retirado',
    };
  }

// 🔥 NUEVO: Simular ausencia
  static Future<Map<String, dynamic>> simulateAbsence() async {
    await Future.delayed(Duration(milliseconds: 500));
    DashboardServiceMock.simulateAbsence();

    return {
      'success': true,
      'message': 'Ausencia registrada',
      'absenceCount': DashboardServiceMock.getAbsenceCount(),
    };
  }
}