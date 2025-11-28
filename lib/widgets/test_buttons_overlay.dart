// dart
import 'package:flutter/material.dart';
import '../services/reservation_service_mock.dart';
import '../services/dashboard_service_mock.dart';
import '../screens/absence_penalty_screen.dart';
import '../utils/app_colors.dart';

class TestButtonsOverlay extends StatefulWidget {
  final bool hasActiveReservation;
  final bool hasActiveSession;
  final VoidCallback onRefresh;

  const TestButtonsOverlay({
    Key? key,
    required this.hasActiveReservation,
    required this.hasActiveSession,
    required this.onRefresh,
  }) : super(key: key);

  @override
  State<TestButtonsOverlay> createState() => _TestButtonsOverlayState();
}

class _TestButtonsOverlayState extends State<TestButtonsOverlay> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Expanded Menu
          if (_isExpanded) ...[
            // Simular Llegada
            if (widget.hasActiveReservation && !widget.hasActiveSession)
              _buildTestButton(
                icon: Icons.directions_car,
                label: 'Llegada',
                color: AppColors.successGreen,
                onTap: () async {
                  final result = await ReservationServiceMock.simulateArrival();
                  if (result['success']) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 20),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Carro detectado - Sesión iniciada',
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
                    widget.onRefresh();
                    setState(() => _isExpanded = false);
                  }
                },
              ),

            SizedBox(height: 12),

            // Simular Salida
            if (widget.hasActiveSession)
              _buildTestButton(
                icon: Icons.exit_to_app,
                label: 'Salida',
                color: AppColors.infoBlue,
                onTap: () async {
                  final result = await ReservationServiceMock.simulateExit();
                  if (result['success']) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white, size: 20),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Carro retirado - Sesión finalizada',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: AppColors.infoBlue,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: EdgeInsets.only(top: 80, left: 16, right: 16),
                        duration: Duration(seconds: 3),
                      ),
                    );
                    widget.onRefresh();
                    setState(() => _isExpanded = false);
                  }
                },
              ),

            SizedBox(height: 12),

            // Simular Ausencia
            if (widget.hasActiveReservation && !widget.hasActiveSession)
              _buildTestButton(
                icon: Icons.warning_amber_rounded,
                label: 'Ausencia',
                color: AppColors.errorRed,
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.errorRed, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'Simular Ausencia',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      content: Text(
                        '¿Estás seguro? Esto generará una ausencia y cancelará la reserva actual.',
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
                            'Cancelar',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 16),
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
                          ),
                          child: Text(
                            'Confirmar',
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
                    final result = await ReservationServiceMock.simulateAbsence();
                    if (result['success']) {
                      final absenceCount = result['absenceCount'] ?? 1;

                      widget.onRefresh();
                      setState(() => _isExpanded = false);

                      // 🔥 Mostrar modal de penalidad usando el espacio real de la reserva
                      await showDialog(
                        context: context,
                        barrierDismissible: absenceCount < 3,
                        builder: (context) {
                          final details = DashboardServiceMock.getAbsenceDetails();
                          final reservedSpace = details.isNotEmpty ? details.last['spaceCode'] : 'A';

                          return AbsencePenaltyScreen(
                            absenceCount: absenceCount,
                            spaceCode: reservedSpace,
                            absenceDate: DateTime.now(),
                          );
                        },
                      );
                    }
                  }
                },
              ),

            SizedBox(height: 16),
          ],

          // Main Toggle Button
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.primaryBlue.withOpacity(0.8),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.4),
                    blurRadius: 15,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _isExpanded ? Icons.close : Icons.science_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
