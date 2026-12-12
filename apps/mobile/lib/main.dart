import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'auth_state.dart';
import 'screens/login_screen.dart';
import 'screens/elderly_home_screen.dart';
import 'screens/caregiver_home_screen.dart';
import 'screens/admin_home_screen.dart';
import 'services/notification_service.dart';
import 'services/fcm_service.dart';
import 'locale_state.dart';
import 'app_navigator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  FcmService().init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()..init()),
        ChangeNotifierProvider(create: (_) => LocaleState()..init()),
      ],
      child: CareMindApp(),
    ),
  );
}

class CareMindApp extends StatelessWidget {
  const CareMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleState>(
      builder: (context, localeState, _) {
        return MaterialApp(
          navigatorKey: rootNavigatorKey,
          title: 'CareMind',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: Locale(localeState.locale),
          home: const AuthRouter(),
        );
      },
    );
  }
}

class AuthRouter extends StatelessWidget {
  const AuthRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthState>(
      builder: (context, auth, child) {
        if (auth.isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Center(
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.primary,
                ),
              ),
            ),
          );
        }

        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        switch (auth.role) {
          case 'Elderly':
            return ElderlyHomeScreen();
          case 'Caregiver':
            return CaregiverHomeScreen();
          case 'Admin':
            return const AdminHomeScreen();
          default:
            return const LoginScreen();
        }
      },
    );
  }
}
