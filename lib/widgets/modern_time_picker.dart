import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ModernTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;
  final DateTime minimumTime;
  final DateTime selectedDate;
  final Function(TimeOfDay) onTimeSelected;

  const ModernTimePicker({
    Key? key,
    required this.initialTime,
    required this.minimumTime,
    required this.selectedDate,
    required this.onTimeSelected,
  }) : super(key: key);

  @override
  State<ModernTimePicker> createState() => _ModernTimePickerState();
}

class _ModernTimePickerState extends State<ModernTimePicker> {
  late int selectedHour;
  late int selectedMinute;
  late bool isAM;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    selectedHour = now.hour == 0 ? 12 : (now.hour > 12 ? now.hour - 12 : now.hour);
    selectedMinute = (now.minute ~/ 15) * 15;
    isAM = now.hour < 12;
  }

  void _updateTime() {
    int hour24 = selectedHour == 12 ? 0 : selectedHour;
    if (!isAM) hour24 += 12;
    widget.onTimeSelected(TimeOfDay(hour: hour24, minute: selectedMinute));
  }

  bool _isTimeDisabled(int hour, int minute) {
    // Convertir hora de 12h a 24h
    int hour24 = hour == 12 ? (isAM ? 0 : 12) : (isAM ? hour : hour + 12);

    final testTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      hour24,
      minute,
    );

    return testTime.isBefore(widget.minimumTime);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Text(
            'Seleccionar Hora',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 24),

          // Time Display
          Container(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryBlue,
                  AppColors.primaryBlue.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTimeUnit(selectedHour.toString().padLeft(2, '0'), true),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    ':',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                _buildTimeUnit(selectedMinute.toString().padLeft(2, '0'), false),
                SizedBox(width: 16),
                _buildPeriodSelector(),
              ],
            ),
          ),

          SizedBox(height: 24),

          // Hour Selector
          Text(
            'Hora',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 12),
          _buildHourGrid(),

          SizedBox(height: 24),

          // Minute Selector
          Text(
            'Minutos',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
            ),
          ),
          SizedBox(height: 12),
          _buildMinuteGrid(),

          SizedBox(height: 24),

          // Confirm Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _updateTime();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Confirmar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(String value, bool isHour) {
    return Text(
      value,
      style: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontFamily: 'Inter',
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPeriodButton('AM', isAM),
        SizedBox(height: 4),
        _buildPeriodButton('PM', !isAM),
      ],
    );
  }

  Widget _buildPeriodButton(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isAM = label == 'AM';
          _updateTime();
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? AppColors.primaryBlue : Colors.white,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }

  Widget _buildHourGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.2,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final hour = index + 1;
        final isSelected = selectedHour == hour;
        final isDisabled = _isTimeDisabled(hour, selectedMinute);

        return GestureDetector(
          onTap: isDisabled ? null : () {
            setState(() {
              selectedHour = hour;
              _updateTime();
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isDisabled
                  ? AppColors.backgroundLight.withOpacity(0.5)
                  : (isSelected ? AppColors.primaryBlue : AppColors.backgroundLight),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDisabled
                    ? AppColors.borderLight.withOpacity(0.5)
                    : (isSelected ? AppColors.primaryBlue : AppColors.borderLight),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                hour.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDisabled
                      ? AppColors.textMuted.withOpacity(0.5)
                      : (isSelected ? Colors.white : AppColors.textPrimary),
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMinuteGrid() {
    final minutes = [0, 15, 30, 45];

    return Row(
      children: minutes.map((minute) {
        final isSelected = selectedMinute == minute;
        final isDisabled = _isTimeDisabled(selectedHour, minute);

        return Expanded(
          child: GestureDetector(
            onTap: isDisabled ? null : () {
              setState(() {
                selectedMinute = minute;
                _updateTime();
              });
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4),
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDisabled
                    ? AppColors.backgroundLight.withOpacity(0.5)
                    : (isSelected ? AppColors.primaryBlue : AppColors.backgroundLight),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDisabled
                      ? AppColors.borderLight.withOpacity(0.5)
                      : (isSelected ? AppColors.primaryBlue : AppColors.borderLight),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  minute.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDisabled
                        ? AppColors.textMuted.withOpacity(0.5)
                        : (isSelected ? Colors.white : AppColors.textPrimary),
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}