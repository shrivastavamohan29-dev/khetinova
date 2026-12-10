import 'package:flutter/material.dart';
import 'farmer_navigation_screen.dart';
import 'retailer_dashboard_screen.dart';
import 'student_dashboard_screen.dart';
import 'teacher_dashboard_screen.dart';
import 'officer_dashboard_screen.dart';
import 'main_navigation_screen.dart';

/// Routes to the correct dashboard based on the authenticated user's role.
class RoleRouterScreen extends StatelessWidget {
  final String role;
  final String userName;

  const RoleRouterScreen({
    super.key,
    required this.role,
    this.userName = '',
  });

  @override
  Widget build(BuildContext context) {
    switch (role.toLowerCase()) {
      case 'farmer':
        return FarmerNavigationScreen(farmerName: userName.isNotEmpty ? userName : 'Farmer');

      case 'retailer':
        return RetailerDashboardScreen(shopName: userName.isNotEmpty ? '$userName\'s Agri Shop' : 'Agri Shop');

      case 'student':
        return StudentDashboardScreen(studentName: userName.isNotEmpty ? userName : 'Student');

      case 'teacher':
        return TeacherDashboardScreen(teacherName: userName.isNotEmpty ? userName : 'Professor');

      case 'institution':
        return TeacherDashboardScreen(
          teacherName: userName.isNotEmpty ? userName : 'Institution',
          isInstitution: true,
        );

      case 'officer':
        return OfficerDashboardScreen(officerName: userName.isNotEmpty ? userName : 'Agriculture Officer');

      // buyer, expert, service_provider, admin → default farmer-style nav
      default:
        return MainNavigationScreen();
    }
  }
}
