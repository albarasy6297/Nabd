import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'data/demo_service.dart';
import 'data/donor_service.dart';
import 'navigation.dart';
import 'state/donor_model.dart';
import 'ui/confirmation_page.dart';
import 'ui/home_page.dart';
import 'ui/register_page.dart';
import 'ui/request_page.dart';
import 'ui/sign_in_page.dart';
import 'ui/splash_page.dart';

/// Run with `--dart-define=NABD_LIVE=true` to use the Laravel server.
/// Otherwise the app uses built-in demo data and needs no server.
const live = bool.fromEnvironment('NABD_LIVE');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final DonorService api = live
      ? HospitalApi(http.Client(), const FlutterSecureStorage())
      : DemoHospital();
  final navigation = AppNavigation();
  runApp(NabdApp(model: DonorModel(api, navigation), navigation: navigation));
}

class NabdApp extends StatefulWidget {
  const NabdApp({super.key, required this.model, required this.navigation});
  final DonorModel model;
  final AppNavigation navigation;
  @override
  State<NabdApp> createState() => _NabdAppState();
}

class _NabdAppState extends State<NabdApp> with WidgetsBindingObserver {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.model.onNewMatch = (request) => messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text('New request from ${request.hospital}'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => widget.model.openRequest(request.id),
        ),
      ),
    );
    unawaited(widget.model.restore());
    _startPolling();
  }

  void _startPolling() {
    timer?.cancel();
    timer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => widget.model.refresh(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
      unawaited(widget.model.refresh());
    } else {
      timer?.cancel();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    widget.model.onNewMatch = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const wine = Color(0xff86283f);
    return MaterialApp(
      title: 'Nabd',
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'nabd',
      navigatorKey: widget.navigation.key,
      scaffoldMessengerKey: messenger,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: wine, primary: wine),
        scaffoldBackgroundColor: const Color(0xfffcf9f7),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
        ),
      ),
      routes: {
        '/': (_) => ListenableBuilder(
          listenable: widget.model,
          builder: (_, _) {
            if (widget.model.starting) return const SplashPage();
            if (!widget.model.signedIn) return SignInPage(model: widget.model);
            return HomePage(model: widget.model);
          },
        ),
        '/register': (_) => RegisterPage(model: widget.model),
        '/request': (context) => RequestPage(
          model: widget.model,
          id: ModalRoute.of(context)!.settings.arguments as int,
        ),
        '/confirmation': (context) => ConfirmationPage(
          model: widget.model,
          id: ModalRoute.of(context)!.settings.arguments as int,
        ),
      },
    );
  }
}
