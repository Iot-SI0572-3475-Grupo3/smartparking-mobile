import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/auth_service_mock.dart';
import '../screens/dashboard_screen.dart';
import '../screens/reservations_history_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/login_screen.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;

  const AppDrawer({
    Key? key,
    required this.currentRoute,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(24, 60, 24, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.primaryBlue.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Juan Pérez',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Inter',
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'test@upc.edu.pe',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    title: 'Inicio',
                    route: 'dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'dashboard') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => DashboardScreen()),
                        );
                      }
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.history_outlined,
                    selectedIcon: Icons.history,
                    title: 'Historial de Reservas',
                    route: 'history',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'history') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReservationsHistoryScreen()),
                        );
                      }
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person,
                    title: 'Perfil',
                    route: 'profile',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'profile') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ProfileScreen()),
                        );
                      }
                    },
                  ),
                  Divider(height: 32, thickness: 1),
                  _buildMenuItem(
                    context,
                    icon: Icons.logout,
                    selectedIcon: Icons.logout,
                    title: 'Cerrar Sesión',
                    route: '',
                    isDestructive: true,
                    onTap: () async {
                      await AuthServiceMock.logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                            (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),

            // Footer
            Container(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Divider(height: 1),
                  SizedBox(height: 16),
                  Text(
                    'SmartParking v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      fontFamily: 'Inter',
                    ),
                  ),
                  Text(
                    'UPC IoT System',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required IconData selectedIcon,
        required String title,
        required String route,
        required VoidCallback onTap,
        bool isDestructive = false,
      }) {
    final isSelected = currentRoute == route;
    final color = isDestructive
        ? AppColors.errorRed
        : (isSelected ? AppColors.primaryBlue : AppColors.textSecondary);

    return ListTile(
      leading: Icon(
        isSelected ? selectedIcon : icon,
        color: color,
        size: 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: color,
          fontFamily: 'Inter',
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppColors.primaryBlue.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      onTap: onTap,
    );
  }
}