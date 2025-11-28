import 'package:flutter/material.dart';
import '../models/parking_space_model.dart';
import '../utils/app_colors.dart';

class ParkingSpaceCard extends StatelessWidget {
  final ParkingSpaceModel space;
  final VoidCallback? onTap;
  final bool isSelected;

  const ParkingSpaceCard({
    Key? key,
    required this.space,
    this.onTap,
    this.isSelected = false,
  }) : super(key: key);

  Color get _statusColor {
    if (space.isAvailable) return AppColors.successGreen;
    if (space.isReserved) return AppColors.infoBlue;
    if (space.isOccupied) return AppColors.errorRed;
    return AppColors.mediumGray;
  }

  Color get _backgroundColor {
    if (space.isAvailable) return AppColors.successGreen.withOpacity(0.08);
    if (space.isReserved) return AppColors.infoBlue.withOpacity(0.08);
    if (space.isOccupied) return AppColors.errorRed.withOpacity(0.08);
    return AppColors.mediumGray.withOpacity(0.08);
  }

  String get _statusText {
    if (space.isAvailable) return 'Libre';
    if (space.isReserved) return 'Reservado';
    if (space.isOccupied) return 'Ocupado';
    return 'Mantenimiento';
  }

  IconData get _statusIcon {
    if (space.isAvailable) return Icons.check_circle;
    if (space.isReserved) return Icons.schedule;
    if (space.isOccupied) return Icons.directions_car;
    return Icons.build;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: space.isAvailable ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : _statusColor.withOpacity(0.3),
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _statusIcon,
                color: _statusColor,
                size: 22,
              ),
            ),
            SizedBox(height: 8),
            Text(
              space.code,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontFamily: 'Inter',
              ),
            ),
            SizedBox(height: 6),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _statusText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _statusColor,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}