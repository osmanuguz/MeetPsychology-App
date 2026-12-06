import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'models/user_profile.dart';
import 'screens/client_home_screen.dart';
import 'screens/expert_home_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/splash_onboarding_screen.dart';
import 'services/app_lock_service.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppPreferencesService.loadLanguage();
  runApp(const MeetPsychologyApp());
}

class MeetPsychologyApp extends StatelessWidget {
  const MeetPsychologyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (_, themeMode, _) {
        return MaterialApp(
          title: 'MeetPsychology',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: const BrandedSplashGate(child: _AuthGate()),
        );
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = authSnap.data;
        if (user == null) {
          return const LandingScreen();
        }

        return StreamBuilder<UserProfile?>(
          stream: authService.watchProfile(user.uid),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = profileSnap.data ??
                UserProfile(
                  uid: user.uid,
                  adSoyad: user.displayName ?? 'Kullanıcı',
                  email: user.email ?? '',
                  role: 'danisan',
                );

            if (profile.role == 'uzman') {
              return ExpertHomeScreen(profile: profile);
            }
            return ClientHomeScreen(profile: profile);
          },
        );
      },
    );
  }
}
