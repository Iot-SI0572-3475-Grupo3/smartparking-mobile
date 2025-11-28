import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/dashboard_service_mock.dart';

class AbsencePenaltyScreen extends StatelessWidget {
  final int absenceCount;
  final String spaceCode;
  final DateTime absenceDate;

  const AbsencePenaltyScreen({
    Key? key,
    required this.absenceCount,
    required this.spaceCode,
    required this.absenceDate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (absenceCount >= 3) {
      return _buildSuspendedView(context);
    } else if (absenceCount == 2) {
      return _build2ndAbsenceView(context);
    } else {
      return _build1stAbsenceView(context);
    }
  }

  // 🔥 Primera Ausencia (1/3)
  Widget _build1stAbsenceView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Container(
          margin: EdgeInsets.all(24),
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Color(0xFFFFF9C4),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Botón cerrar
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Icono de advertencia
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.warningYellow.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 50,
                  color: AppColors.warningYellow,
                ),
              ),

              SizedBox(height: 24),

              // Título
              Text(
                '⚠️ AUSENCIA REGISTRADA',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 32),

              // Contador de ausencias
              Text(
                'Tienes 1 ausencia (1/3)',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 16),

              // Detalles
              Text(
                'No llegaste a tu reserva del\n${_formatDate(absenceDate)} - Espacio $spaceCode',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 32),

              // Información de política
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.infoBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.infoBlue.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.infoBlue, size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Política de Ausencias',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.infoBlue,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _buildPolicyPoint('• 3 ausencias = suspensión de 7 días'),
                    _buildPolicyPoint('• Las ausencias no se borran'),
                    _buildPolicyPoint('• Cancela tu reserva si no vas a llegar'),
                  ],
                ),
              ),

              SizedBox(height: 32),

              // Botón Entendido
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Entendido',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 Segunda Ausencia (2/3) - ADVERTENCIA FINAL
  Widget _build2ndAbsenceView(BuildContext context) {
    final absenceDetails = DashboardServiceMock.getAbsenceDetails();

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: Container(
          margin: EdgeInsets.all(24),
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Color(0xFFFFF9C4),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icono de advertencia
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.warningYellow.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 55,
                  color: AppColors.warningYellow,
                ),
              ),

              SizedBox(height: 24),

              // Título
              Text(
                '⚠️ ADVERTENCIA FINAL',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 28),

              // Contador de ausencias
              Text(
                'Tienes 2 ausencias (2/3)',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 16),

              // Advertencia
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.errorRed.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'Una ausencia más y tu cuenta será\nsuspendida por 7 días',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.errorRed,
                    fontFamily: 'Inter',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 28),

              // Lista de ausencias
              Text(
                'Ausencias registradas:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontFamily: 'Inter',
                ),
              ),

              SizedBox(height: 12),

              ...absenceDetails.map((absence) => Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '• ${_formatDate(absence['date'])} - No llegaste a Espacio ${absence['spaceCode']}',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter',
                  ),
                ),
              )).toList(),

              SizedBox(height: 32),

              // Botón
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Entendido',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 Tercera Ausencia (3/3) - CUENTA SUSPENDIDA
  Widget _buildSuspendedView(BuildContext context) {
    final suspensionEndDate = DateTime.now().add(Duration(days: 7));
    final absenceDetails = DashboardServiceMock.getAbsenceDetails();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          'SmartParking',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: 600),
            padding: EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icono de bloqueo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    size: 60,
                    color: AppColors.errorRed,
                  ),
                ),

                SizedBox(height: 28),

                // Título
                Text(
                  '🔒 Cuenta suspendida',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter',
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 16),

                // Descripción
                Text(
                  'Has alcanzado 3 ausencias. Tu cuenta está suspendida temporalmente.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 32),

                // Separador
                Container(
                  height: 1,
                  color: AppColors.borderLight,
                ),

                SizedBox(height: 32),

                // Suspendida hasta
                Text(
                  'Suspendida hasta:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    fontFamily: 'Inter',
                  ),
                ),

                SizedBox(height: 12),

                Text(
                  _formatSuspensionDate(suspensionEndDate),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                    fontFamily: 'Inter',
                  ),
                ),

                SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.access_time, size: 18, color: AppColors.textMuted),
                    SizedBox(width: 8),
                    Text(
                      _getRemainingTime(suspensionEndDate),
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textMuted,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 32),

                // Separador
                Container(
                  height: 1,
                  color: AppColors.borderLight,
                ),

                SizedBox(height: 32),

                // Tus ausencias
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'TUS AUSENCIAS:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter',
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                SizedBox(height: 16),

                ...absenceDetails.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final absence = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text(
                          '$index.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            fontFamily: 'Inter',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${_formatDate(absence['date'])} - No llegaste a Espacio ${absence['spaceCode']}',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                SizedBox(height: 32),

                // Separador
                Container(
                  height: 1,
                  color: AppColors.borderLight,
                ),

                SizedBox(height: 32),

                // Durante la suspensión
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DURANTE LA SUSPENSIÓN:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter',
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                SizedBox(height: 16),

                _buildBulletPoint('No puedes crear reservas'),
                _buildBulletPoint('No puedes usar los espacios'),
                _buildBulletPoint('Tu contador se reiniciará a 0/3 cuando termine la suspensión'),

                SizedBox(height: 32),

                // Separador
                Container(
                  height: 1,
                  color: AppColors.borderLight,
                ),

                SizedBox(height: 32),

                // Cómo evitar futuras suspensiones
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'CÓMO EVITAR FUTURAS SUSPENSIONES:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      fontFamily: 'Inter',
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                SizedBox(height: 16),

                _buildBulletPoint('Llega siempre dentro de los 30 min'),
                _buildBulletPoint('Cancela tu reserva si no vas a llegar'),
                _buildBulletPoint('Planifica con tiempo'),

                SizedBox(height: 36),

                // Botón Entendido
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Entendido',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
          fontFamily: 'Inter',
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                fontFamily: 'Inter',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String _formatSuspensionDate(DateTime date) {
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${date.day} de ${months[date.month - 1]} ${date.year}';
  }

  String _getRemainingTime(DateTime suspensionEnd) {
    final now = DateTime.now();
    final difference = suspensionEnd.difference(now);
    final days = difference.inDays;
    final hours = difference.inHours % 24;

    return 'Te quedan $days días, $hours horas';
  }
}