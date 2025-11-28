import '../models/reservation_model.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ReservationService {
  // Create Reservation
  static Future<Map<String, dynamic>> createReservation({
    required String spaceId,
    required DateTime startTime,
  }) async {
    final token = await AuthService.getToken();

    final response = await ApiService.post(
      endpoint: '/reservation',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'spaceId': spaceId,
        'startTime': startTime.toIso8601String(),
      },
    );

    if (response['success']) {
      final reservation = ReservationModel.fromJson(response['data']);
      return {
        'success': true,
        'data': reservation,
        'message': 'Reserva creada exitosamente',
      };
    }

    return response;
  }

  // Cancel Reservation
  static Future<Map<String, dynamic>> cancelReservation({
    required String reservationId,
  }) async {
    final token = await AuthService.getToken();

    final response = await ApiService.post(
      endpoint: '/reservation/$reservationId/cancel',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {},
    );

    return response;
  }

  // Confirm Arrival
  static Future<Map<String, dynamic>> confirmArrival({
    required String reservationId,
  }) async {
    final token = await AuthService.getToken();

    final response = await ApiService.post(
      endpoint: '/reservation/$reservationId/confirm',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {},
    );

    return response;
  }
}