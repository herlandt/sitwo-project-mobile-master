import 'package:flutter/material.dart';
import '../screens/register_screen.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/enhanced_schedule_appointment_screen.dart';
import '../screens/enhanced_my_appointments_screen.dart';
import '../screens/receptionist_dashboard_screen.dart';
import '../screens/notification_settings_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/tenant_selection_screen.dart';
import '../screens/medical_history_screen.dart';
import '../screens/digital_consent_screen.dart';
import '../screens/test_connection_screen.dart';

class AppRoutes {
  // Rutas definidas como constantes
  static const String tenantSelection = '/tenant-selection';
  static const String register = '/register';
  static const String login = '/login';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String myAppointments = '/my-appointments';
  static const String appointments = '/appointments';
  static const String splash = '/splash';
  static const String scheduleAppointment = '/schedule-appointment';
  static const String receptionistDashboard = '/receptionist-dashboard';
  static const String notificationSettings = '/notification-settings';
  static const String medicalHistory = '/medical-history';
  static const String digitalConsent = '/digital-consent';
  static const String testConnection = '/test-connection'; // ← NUEVO

  // Mapa de rutas - fácil de mantener

  static Map<String, WidgetBuilder> get routes {
    return {
      tenantSelection: (context) => const TenantSelectionScreen(),
      register: (context) => const RegisterScreen(),
      login: (context) => const LoginScreen(),
      home: (context) => const HomeScreen(),
      scheduleAppointment:
          (context) => const EnhancedScheduleAppointmentScreen(),
      myAppointments: (context) => const EnhancedMyAppointmentsScreen(),
      testConnection: (context) => const TestConnectionScreen(), // ← NUEVO
      receptionistDashboard: (context) => const ReceptionistDashboardScreen(),
      notificationSettings: (context) => const NotificationSettingsScreen(),
      profile: (context) => const ProfileScreen(),
      medicalHistory: (context) => const MedicalHistoryScreen(),
    };
  }

  // Rutas dinámicas - para rutas con parámetros
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case digitalConsent:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (context) => DigitalConsentScreen(
                appointmentId: args['appointmentId'],
                treatmentType: args['treatmentType'],
                patientId: args['patientId'], // ✅ Agregado
              ),
        );

      // Ruta por defecto si no encuentra la ruta
      default:
        return MaterialPageRoute(
          builder:
              (context) => Scaffold(
                appBar: AppBar(title: const Text('Página no encontrada')),
                body: const Center(
                  child: Text('Error 404 - Pantalla no encontrada'),
                ),
              ),
        );
    }
  }

  // Métodos de navegación helper - para usar en toda la app
  static void navigateToTenantSelection(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      tenantSelection,
      (route) => false,
    );
  }

  static void navigateToLogin(BuildContext context) {
    Navigator.pushNamed(context, login);
  }

  static void navigateToRegister(BuildContext context) {
    Navigator.pushNamed(context, register);
  }

  static void navigateToHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, home);
  }

  static void navigateToProfile(BuildContext context) {
    Navigator.pushNamed(context, profile);
  }

  static void navigateToMedicalHistory(BuildContext context) {
    Navigator.pushNamed(context, medicalHistory);
  }

  static void navigateToDigitalConsent(
    BuildContext context,
    int appointmentId,
    String treatmentType,
  ) {
    Navigator.pushNamed(
      context,
      digitalConsent,
      arguments: {
        'appointmentId': appointmentId,
        'treatmentType': treatmentType,
      },
    );
  }

  static void navigateToScheduleAppointment(BuildContext context) {
    Navigator.pushNamed(context, scheduleAppointment);
  }

  static void navigateToMyAppointments(BuildContext context) {
    Navigator.pushNamed(context, myAppointments);
  }

  static void navigateToReceptionistDashboard(BuildContext context) {
    Navigator.pushReplacementNamed(context, receptionistDashboard);
  }

  static void navigateToNotificationSettings(BuildContext context) {
    Navigator.pushNamed(context, notificationSettings);
  }

  // Navegación con reemplazo de toda la pila (para logout)
  static void navigateAndClearStack(BuildContext context, String routeName) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }
}
