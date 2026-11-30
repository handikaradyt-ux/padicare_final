import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/account_profile.dart';
import 'screens/expert_examinations_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/classifier_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/examination_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi potret untuk kemudahan operasional di sawah
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  String? firebaseSetupError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    firebaseSetupError =
        'Firebase belum tersambung. Jalankan flutterfire configure.\n$error';
  }

  final classifierService = ClassifierService();
  await classifierService.loadModel();

  runApp(
    PadiCareApp(
      classifierService: classifierService,
      firebaseSetupError: firebaseSetupError,
    ),
  );
}

class PadiCareApp extends StatelessWidget {
  final ClassifierService classifierService;
  final String? firebaseSetupError;

  const PadiCareApp({
    super.key,
    required this.classifierService,
    this.firebaseSetupError,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadiCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: firebaseSetupError != null
          ? FirebaseSetupScreen(message: firebaseSetupError!)
          : Firebase.apps.isEmpty
          ? HomeScreen(classifierService: classifierService)
          : _AuthenticationGate(
              classifierService: classifierService,
              authService: FirebaseAuthService(),
              examinationService: ExaminationService(),
            ),
    );
  }
}

class _AuthenticationGate extends StatelessWidget {
  const _AuthenticationGate({
    required this.classifierService,
    required this.authService,
    required this.examinationService,
  });

  final ClassifierService classifierService;
  final FirebaseAuthService authService;
  final ExaminationService examinationService;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: authService.authStateChanges,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return AuthScreen(authService: authService);
      return StreamBuilder<AccountProfile?>(
        stream: authService.watchProfile(user.uid),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (profileSnapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Profil akun belum dapat dimuat.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: authService.signOut,
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          final profile = profileSnapshot.data;
          if (profile == null) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      const Text(
                        'Menyiapkan profil akun…',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: authService.signOut,
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (profile.status == AccountStatus.pending) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.hourglass_top, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'Menunggu aktivasi akun penyuluh',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Akun Anda dapat digunakan setelah diaktifkan oleh administrator.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: authService.signOut,
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (profile.status == AccountStatus.inactive) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Akun dinonaktifkan. Hubungi administrator.'),
                    TextButton(
                      onPressed: authService.signOut,
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (profile.role == AccountRole.penyuluh) {
            return ExpertExaminationsScreen(
              profile: profile,
              examinationService: examinationService,
              onSignOut: authService.signOut,
            );
          }
          return HomeScreen(
            classifierService: classifierService,
            profile: profile,
            onSignOut: authService.signOut,
            examinationService: examinationService,
          );
        },
      );
    },
  );
}
