import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/election_provider.dart';
import 'theme/app_theme.dart';

// Splash
import 'screens/splash_screen.dart';

// Auth
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/verify_email_screen.dart';

// Voter
import 'screens/home_screen.dart';
import 'screens/voter/profile_screen.dart';
import 'screens/voter/candidate_profile_screen.dart';
import 'screens/voter/vote_success_screen.dart';
import 'screens/voter/results_screen.dart';

// Election
import 'screens/election/election_detail_screen.dart';

// Admin
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/manage_elections_screen.dart';
import 'screens/admin/manage_positions_screen.dart';
import 'screens/admin/manage_candidates_screen.dart';
import 'screens/admin/statistics_screen.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('am'), Locale('or')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const HUSUElectionApp(),
    ),
  );
}

class HUSUElectionApp extends StatelessWidget {
  const HUSUElectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ElectionProvider()),
      ],
      child: MaterialApp(
        title: 'HUSU Elections',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        initialRoute: '/',
        routes: {
          // Splash
          '/': (_) => const SplashScreen(),

          // Auth
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/forgot-password': (_) => const ForgotPasswordScreen(),
          '/verify-email': (_) => const VerifyEmailScreen(),

          // Voter
          '/home': (_) => const HomeScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/candidate-profile': (_) => const CandidateProfileScreen(),
          '/vote-success': (_) => const VoteSuccessScreen(),
          '/results': (_) => const ResultsScreen(),

          // Election detail
          '/election-detail': (_) => const ElectionDetailScreen(),

          // Admin
          '/admin/dashboard': (_) => const AdminDashboardScreen(),
          '/admin/elections': (_) => const ManageElectionsScreen(),
          '/admin/positions': (_) => const ManagePositionsScreen(),
          '/admin/candidates': (_) => const ManageCandidatesScreen(),
          '/admin/statistics': (_) => const StatisticsScreen(),
        },
      ),
    );
  }
}
