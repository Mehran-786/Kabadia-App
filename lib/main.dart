import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_home.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/collector/collector_home.dart';
import 'screens/seller/seller_home.dart';
import 'services/auth_service.dart';
import 'services/prefs_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to Supabase (set the URL and key in lib/config/app_config.dart).
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  runApp(const KabadiwalaApp());
}

class KabadiwalaApp extends StatelessWidget {
  const KabadiwalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Online Kabadiwala',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

// Decides which screen to show: welcome / login / the home of the user's role.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthState>? _subscription;
  bool _loading = true;
  bool _seenWelcome = true;
  String? _error;
  AppUser? _user;

  @override
  void initState() {
    super.initState();
    _start();
    // Runs again whenever the user logs in or out.
    _subscription = db.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn || data.event == AuthChangeEvent.signedOut) {
        _loadProfile();
      }
    });
  }

  Future<void> _start() async {
    _seenWelcome = await PrefsService.seenWelcome();
    await _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await AuthService.currentProfile();
      if (!mounted) return;
      setState(() {
        _user = user;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorText(e);
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: LoadingView());
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Online Kabadiwala'),
          actions: [
            TextButton(
              onPressed: () => db.auth.signOut(),
              child: const Text('Log out', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        body: ErrorView(message: _error!, onRetry: _loadProfile),
      );
    }
    final user = _user;
    if (user == null) {
      if (!_seenWelcome) {
        return WelcomeScreen(onDone: () => setState(() => _seenWelcome = true));
      }
      return const LoginScreen();
    }
    if (user.isAdmin) return AdminHome(user: user);
    if (user.isCollector) return CollectorHome(user: user, onProfileChanged: _loadProfile);
    return SellerHome(user: user, onProfileChanged: _loadProfile);
  }
}
