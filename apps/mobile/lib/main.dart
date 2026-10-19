import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'auth_state.dart';
import 'screens/login_screen.dart';
import 'screens/elderly_home_screen.dart';
import 'screens/caregiver_home_screen.dart';
import 'screens/doctor_home_screen.dart';
import 'screens/admin_home_screen.dart';

import 'locale_state.dart';

void main() {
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
  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleState>(
      builder: (context, localeState, _) {
        return MaterialApp(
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
        if (!auth.isAuthenticated) {
          return LoginScreen();
        }

        switch (auth.role) {
          case 'Elderly':
            return ElderlyHomeScreen();
          case 'Caregiver':
            return CaregiverHomeScreen();
          case 'Doctor':
            return const DoctorHomeScreen();
          case 'Admin':
            return const AdminHomeScreen();
          default:
            return LoginScreen();
        }
      },
    );
  }
}
