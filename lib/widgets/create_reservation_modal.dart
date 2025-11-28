import 'package:flutter/material.dart';
import '../models/parking_space_model.dart';
import '../services/reservation_service_mock.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import 'modern_time_picker.dart';
import 'package:intl/intl.dart';

class CreateReservationModal extends StatefulWidget {
  final List<ParkingSpaceModel> availableSpaces;
  final Function(bool success) onComplete;

  const CreateReservationModal({
    Key? key,
    required this.availableSpaces,
    required this.onComplete,
  }) : super(key: key);

  @override
  State<CreateReservationModal> createState() => _CreateReservationModalState();
}

class _CreateReservationModalState extends State<CreateReservationModal> {
  DateTime _selectedDate = DateTime.now();
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
  }
  String? _selectedSpaceId;
  bool _isLoading = false;
  bool _showSuccess = false;
  Map<String, dynamic>? _reservationSummary;

  String get _formattedDate {
    final months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${_selectedDate.day} de ${months[_selectedDate.month - 1]}';
  }

  String get _formattedTime {
    final hour = _selectedTime.hour.toString().padLeft(2, '0');
    final minute = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.hour >= 12 ? 'p.m.' : 'a.m.';
    return '$hour:$minute $period';
  }

  String get _arrivalDeadline {
    final deadline = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    ).add(Duration(minutes: 30));

    final hour = deadline.hour.toString().padLeft(2, '0');
    final minute = deadline.minute.toString().padLeft(2, '0');
    final period = deadline.hour >= 12 ? 'p.m.' : 'a.m.';
    return '$hour:$minute $period';
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 1)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final now = DateTime.now();
    final minimumTime = now.add(Duration(minutes: 30));

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ModernTimePicker(
          initialTime: _selectedTime,
          minimumTime: minimumTime,
          selectedDate: _selectedDate,
          onTimeSelected: (time) {
            setState(() {
              _selectedTime = time;
            });
          },
        ),
      ),
    );
  }

  Future<void> _handleCreateReservation() async {
    if (_selectedSpaceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Por favor selecciona un espacio'),
          backgroundColor: AppColors.warningYellow,
        ),
      );
      return;
    }

// 🔥 VALIDACIÓN: Verificar que la hora sea al menos 30 minutos en el futuro
    final now = DateTime.now();
    final selectedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final difference = selectedDateTime.difference(now);

    if (difference.inMinutes < 30) {
      // 🔥 Mostrar diálogo de error EN LA MISMA PANTALLA
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.access_time, color: AppColors.errorRed, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tiempo Insuficiente',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Debes reservar con al menos 30 minutos de anticipación.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.infoBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.infoBlue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Selecciona una hora más tarde para poder reservar.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.infoBlue,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                'Entendido',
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
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final startTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final result = await ReservationServiceMock.createReservation(
      spaceId: _selectedSpaceId!,
      startTime: startTime,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      setState(() {
        _showSuccess = true;
        _reservationSummary = {
          'date': _formattedDate,
          'time': _formattedTime,
          'space': widget.availableSpaces
              .firstWhere((s) => s.spaceId == _selectedSpaceId)
              .code,
          'deadline': _arrivalDeadline,
        };
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? 'Error al crear reserva'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showSuccess) {
      return _buildSuccessView();
    }
    return _buildFormView();
  }

  Widget _buildFormView() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reservar Espacio',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        fontFamily: 'Inter',
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Date Picker
                Text(
                  'Fecha',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 8),
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borderLight),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                            fontFamily: 'Inter',
                          ),
                        ),
                        Icon(Icons.calendar_today, color: AppColors.primaryBlue, size: 20),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Time Picker
                Text(
                  'Hora de inicio',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 8),
                InkWell(
                  onTap: _selectTime,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borderLight),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formattedTime,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                            fontFamily: 'Inter',
                          ),
                        ),
                        Icon(Icons.access_time, color: AppColors.primaryBlue, size: 20),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'No necesitas definir hora de salida',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 24),

                // Space Selection
                Text(
                  'Selecciona un espacio',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2,
                  ),
                  itemCount: widget.availableSpaces.length,
                  itemBuilder: (context, index) {
                    final space = widget.availableSpaces[index];
                    final isSelected = _selectedSpaceId == space.spaceId;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedSpaceId = space.spaceId;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryBlue : Colors.white,
                          border: Border.all(
                            color: isSelected ? AppColors.primaryBlue : AppColors.borderLight,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Espacio ${space.code}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 24),

                // Summary
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resumen de Reserva',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          fontFamily: 'Inter',
                        ),
                      ),
                      SizedBox(height: 12),
                      _buildSummaryRow('Fecha', _formattedDate),
                      SizedBox(height: 8),
                      _buildSummaryRow('Hora de inicio', _formattedTime),
                      SizedBox(height: 8),
                      _buildSummaryRow(
                        'Espacio',
                        _selectedSpaceId != null
                            ? 'Espacio ${widget.availableSpaces.firstWhere((s) => s.spaceId == _selectedSpaceId).code}'
                            : '--',
                      ),
                      SizedBox(height: 8),
                      _buildSummaryRow('Debes llegar antes de:', _arrivalDeadline),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                // Warning
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.errorRed, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Las ausencias generan penalidades',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.errorRed,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                // Accept Button
                CustomButton(
                  text: 'Confirmar Reserva',
                  onPressed: _handleCreateReservation,
                  isLoading: _isLoading,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuccessView() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 32),

          // Success Icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.successGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: AppColors.successGreen,
              size: 60,
            ),
          ),
          SizedBox(height: 24),

          Text(
            '¡Reserva Confirmada!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tu espacio ha sido reservado exitosamente',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 32),

          // Summary Card
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Fecha', _reservationSummary!['date']),
                Divider(height: 24),
                _buildSummaryRow('Hora de inicio', _reservationSummary!['time']),
                Divider(height: 24),
                _buildSummaryRow('Espacio', 'Espacio ${_reservationSummary!['space']}'),
                Divider(height: 24),
                _buildSummaryRow('Llegar antes de:', _reservationSummary!['deadline']),
              ],
            ),
          ),
          SizedBox(height: 24),

          CustomButton(
            text: 'Entendido',
            onPressed: () {
              Navigator.pop(context);
              widget.onComplete(true);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}