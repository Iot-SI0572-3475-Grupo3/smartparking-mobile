import 'package:flutter/material.dart';
import '../models/dashboard_data_model.dart';
import '../services/auth_service_mock.dart';
import '../services/dashboard_service_mock.dart';
import '../services/reservation_service_mock.dart';
import '../utils/app_colors.dart';
import '../widgets/app_drawer.dart';
import '../widgets/create_reservation_modal.dart';
import '../widgets/parking_space_card.dart';
import '../widgets/timer_widget.dart';
import '../widgets/test_buttons_overlay.dart';
import 'package:intl/intl.dart';
import 'reservations_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  DashboardDataModel? _dashboardData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await DashboardServiceMock.getDashboardData();

    if (result['success']) {
      setState(() {
        _dashboardData = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result['error'];
        _isLoading = false;
      });
    }
  }

  Future<void> _showCreateReservationModal() async {
    if (_dashboardData == null || _dashboardData!.availableSpaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No hay espacios disponibles'),
          backgroundColor: AppColors.warningYellow,
        ),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateReservationModal(
        availableSpaces: _dashboardData!.availableSpaces,
        onComplete: (success) {
          if (success) {
            _loadDashboardData();
          }
        },
      ),
    );
  }

  Future<void> _handleCancelReservation() async {
    if (_dashboardData?.activeReservation == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.errorRed, size: 28),
            SizedBox(width: 12),
            Text(
              'Cancelar Reserva',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas cancelar tu reserva actual?',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'No',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              'Sí, cancelar',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await ReservationServiceMock.cancelReservation(
        reservationId: _dashboardData!.activeReservation!.reservationId,
      );

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Reserva cancelada exitosamente',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.successGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: EdgeInsets.only(top: 80, left: 16, right: 16),
            duration: Duration(seconds: 3),
          ),
        );
        _loadDashboardData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Error al cancelar reserva'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          'SmartParking',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        centerTitle: false,
      ),
      drawer: AppDrawer(currentRoute: 'dashboard'),
      body: Stack(
        children: [
          _isLoading
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                  strokeWidth: 3,
                ),
                SizedBox(height: 16),
                Text(
                  'Cargando...',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          )
              : _error != null
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 80, color: AppColors.errorRed),
                SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(
                    color: AppColors.errorRed,
                    fontSize: 16,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _loadDashboardData(),
                  icon: Icon(Icons.refresh),
                  label: Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          )
              : RefreshIndicator(
            onRefresh: _loadDashboardData,
            color: AppColors.primaryBlue,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Active Session or Reservation
                  if (_dashboardData!.hasActiveSession)
                    _buildActiveSession()
                  else if (_dashboardData!.hasActiveReservation)
                    _buildActiveReservation()
                  else
                    _buildNewReservationCard(),

                  SizedBox(height: 28),

                  // Available Spaces
                  _buildAvailableSpaces(),

                  SizedBox(height: 28),

                  // Absence Status
                  _buildAbsenceStatusCard(),

                  SizedBox(height: 28),

                  // Recent Sessions
                  _buildRecentSessions(),

                  SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 🔥 Botones de Testing (Overlay)
          TestButtonsOverlay(
            hasActiveReservation: _dashboardData?.hasActiveReservation ?? false,
            hasActiveSession: _dashboardData?.hasActiveSession ?? false,
            onRefresh: _loadDashboardData,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveReservation() {
    final reservation = _dashboardData!.activeReservation!;
    final now = DateTime.now();
    final toleranceStart = reservation.startTime;
    final toleranceEnd = reservation.arrivalDeadline;
    final isInToleranceWindow = now.isAfter(toleranceStart) && now.isBefore(toleranceEnd);

    return Container(
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.infoBlue,
            AppColors.infoBlue.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.infoBlue.withOpacity(0.35),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.schedule, color: Colors.white, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reserva Activa',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Inter',
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Espacio ${reservation.spaceCode}',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.9),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 28),

          // 🔥 Timer de Tolerancia
          if (isInToleranceWindow)
            TimerWidget(
              startTime: now,
              isCountdown: true,
              deadlineTime: toleranceEnd,
            )
          else
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('', reservation.spaceCode, Icons.local_parking),
                      Container(
                        width: 1,
                        height: 50,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildInfoColumn('Hora', DateFormat('HH:mm').format(reservation.startTime), Icons.access_time),
                    ],
                  ),
                ],
              ),
            ),

          SizedBox(height: 24),

          // Arrival Info
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white, size: 24),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isInToleranceWindow
                        ? '⏰ Tolerancia activa - Debes llegar antes de que termine'
                        : 'Tolerancia inicia a las ${DateFormat('HH:mm').format(toleranceStart)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleCancelReservation(),
              icon: Icon(Icons.cancel_outlined, size: 22),
              label: Text(
                'Cancelar Reserva',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.errorRed,
                padding: EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.85),
            fontFamily: 'Inter',
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }

  Widget _buildActiveSession() {
    final session = _dashboardData!.activeSession!;

    return Container(
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.successGreen,
            AppColors.successGreen.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.successGreen.withOpacity(0.35),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
          children: [
      Row(
      children: [
      Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(Icons.directions_car, color: Colors.white, size: 28),
    ),
    SizedBox(width: 16),
    Expanded(
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    'Carro Estacionado',
    style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    fontFamily: 'Inter',
    ),
    ),
    SizedBox(height: 4),
    Text(
    'Sesión Activa',
    style: TextStyle(
    fontSize: 15,
    color: Colors.white.withOpacity(0.9),
    fontFamily: 'Inter',
    ),
    ),
    ],
    ),
    ),
    ],
    ),

    SizedBox(height: 28),

    // Space Display
    Text(
    'Espacio ${session.spaceCode}',
    style: TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    fontFamily: 'Inter',
      height: 1,
    ),
    ),

            SizedBox(height: 28),

            // Timer Widget
            TimerWidget(
              startTime: session.startTime,
              isCountdown: false,
            ),

            SizedBox(height: 24),

            // Session Info
            Container(
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.access_time, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Iniciaste: ${DateFormat('HH:mm a').format(session.startTime)}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Features
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.all_inclusive, color: Colors.white, size: 26),
                        SizedBox(height: 8),
                        Text(
                          'Sin límite',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.sensors, color: Colors.white, size: 26),
                        SizedBox(height: 8),
                        Text(
                          'Salida auto',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 24),
          ],
      ),
    );
  }

  Widget _buildNewReservationCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryBlue.withOpacity(0.15),
                  AppColors.primaryBlue.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_location_alt_rounded,
              size: 45,
              color: AppColors.primaryBlue,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Nueva Reserva',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Encuentra y reserva tu espacio ideal',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
              height: 1.4,
            ),
          ),
          SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_dashboardData!.canReserve && !_dashboardData!.hasActiveReservation) {
                  _showCreateReservationModal();
                }
              },
              icon: Icon(Icons.add_circle_outline, size: 24),
              label: Text(
                'Reservar Espacio',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
          if (!_dashboardData!.canReserve)
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.block, color: AppColors.errorRed, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No puedes reservar debido a suspensión',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvailableSpaces() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Espacios Disponibles',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontFamily: 'Inter',
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_dashboardData!.availableSpaces.length} libres',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.successGreen,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.15,
          ),
          itemCount: _dashboardData!.parkingSpaces.length,
          itemBuilder: (context, index) {
            final space = _dashboardData!.parkingSpaces[index];
            return ParkingSpaceCard(space: space);
          },
        ),
      ],
    );
  }

  Widget _buildAbsenceStatusCard() {
    final absences = _dashboardData!.absenceCount;
    final isWarning = absences >= 2;
    final isCritical = absences >= 3;

    return Container(
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Estado de Ausencias',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 28),
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isCritical
                    ? [AppColors.errorRed.withOpacity(0.2), AppColors.errorRed.withOpacity(0.1)]
                    : isWarning
                    ? [AppColors.warningYellow.withOpacity(0.2), AppColors.warningYellow.withOpacity(0.1)]
                    : [AppColors.primaryBlue.withOpacity(0.15), AppColors.primaryBlue.withOpacity(0.05)],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$absences',
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: isCritical
                      ? AppColors.errorRed
                      : isWarning
                      ? AppColors.warningYellow
                      : AppColors.primaryBlue,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Ausencias registradas',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          if (absences > 0) ...[
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isCritical ? AppColors.errorRed : AppColors.warningYellow).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: isCritical ? AppColors.errorRed : AppColors.warningYellow,
                    size: 26,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      isCritical
                          ? '⛔ Suspendido - No puedes reservar'
                          : isWarning
                          ? '⚠️ Advertencia: Estás cerca de ser suspendido'
                          : '⚠️ Ten cuidado con las ausencias',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isCritical ? AppColors.errorRed : AppColors.warningYellow,
                        fontFamily: 'Inter',
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentSessions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Últimas Sesiones',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontFamily: 'Inter',
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReservationsHistoryScreen()),
                );
              },
              icon: Icon(Icons.arrow_forward, size: 18),
              label: Text(
                'Ver todo',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 15,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: _dashboardData!.recentSessions.isEmpty
              ? Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.history,
                    size: 60,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No hay sesiones registradas',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          )
              : ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _dashboardData!.recentSessions.length > 3 ? 3 : _dashboardData!.recentSessions.length,
            separatorBuilder: (context, index) => Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final session = _dashboardData!.recentSessions[index];
              return ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: session.isCompleted
                        ? AppColors.successGreen.withOpacity(0.12)
                        : AppColors.errorRed.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      session.spaceCode,
                      style: TextStyle(
                        color: session.isCompleted ? AppColors.successGreen : AppColors.errorRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                title: Text(
                  'Espacio ${session.spaceCode}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: 'Inter',
                  ),
                ),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(session.startTime),
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Inter',
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: session.isCompleted
                        ? AppColors.successGreen.withOpacity(0.1)
                        : AppColors.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    session.isCompleted ? 'Completada' : 'Ausencia',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: session.isCompleted ? AppColors.successGreen : AppColors.errorRed,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}