import '../models/dashboard_data_model.dart';
import '../models/parking_space_model.dart';
import '../models/reservation_model.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'auth_service.dart';

class DashboardService {
  // Get Dashboard Data
  static Future<Map<String, dynamic>> getDashboardData() async {
    final token = await AuthService.getToken();

    final response = await ApiService.get(
      endpoint: '/reservation/dashboard',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response['success']) {
      final dashboardData = DashboardDataModel.fromJson(response['data']);
      return {
        'success': true,
        'data': dashboardData,
      };
    }

    return response;
  }

  // Get Available Parking Spaces
  static Future<Map<String, dynamic>> getAvailableSpaces() async {
    final token = await AuthService.getToken();

    final response = await ApiService.get(
      endpoint: '/space-iot/parking-spaces',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response['success']) {
      final spaces = (response['data'] as List)
          .map((space) => ParkingSpaceModel.fromJson(space))
          .toList();

      return {
        'success': true,
        'data': spaces,
      };
    }

    return response;
  }

  // Get Active Reservation
  static Future<Map<String, dynamic>> getActiveReservation() async {
    final token = await AuthService.getToken();

    final response = await ApiService.get(
      endpoint: '/reservation/active',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response['success'] && response['data'] != null) {
      final reservation = ReservationModel.fromJson(response['data']);
      return {
        'success': true,
        'data': reservation,
      };
    }

    return response;
  }
}