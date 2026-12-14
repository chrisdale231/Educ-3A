import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/start_screen.dart';
import 'screens/animated_splash_screen.dart';
import 'services/app_state.dart';
import 'services/audio_service.dart';
import 'services/backend_config.dart';
import 'services/student_sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (BackendConfig.isConfigured) {
    await Supabase.initialize(
      url: BackendConfig.supabaseUrl,
      publishableKey: BackendConfig.supabasePublishableKey,
      authOptions: const FlutterAuthClientOptions(
        persistSession: true,
      ),
    );

    debugPrint('Supabase initialized for ${BackendConfig.supabaseUrl}');
  } else {
    debugPrint(
      'Supabase is not configured. Check services/backend_config.dart.',
    );
  }

  final state = AppState();
  await state.load();

  final audio = AudioService(state);

  runApp(FluidScienceApp(state: state, audio: audio));
}

class FluidScienceApp extends StatefulWidget {
  const FluidScienceApp({
    super.key,
    required this.state,
    required this.audio,
  });

  final AppState state;
  final AudioService audio;

  @override
  State<FluidScienceApp> createState() => _FluidScienceAppState();
}

class _FluidScienceAppState extends State<FluidScienceApp>
    with WidgetsBindingObserver {
  bool _showStartScreen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.addListener(_refresh);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final profilePhase = widget.state.sync.profilePhase;
      if (profilePhase == SyncPhase.pending ||
          profilePhase == SyncPhase.error) {
        widget.state.sync.syncProfileNow();
      }
    }
  }

  void _finishIntro() {
    if (!mounted || _showStartScreen) return;
    setState(() => _showStartScreen = true);
    widget.audio.start();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.state.removeListener(_refresh);
    widget.audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = widget.state.lightMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fluid Science',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF117EAF),
          brightness: light ? Brightness.light : Brightness.dark,
        ),
        scaffoldBackgroundColor:
            light ? const Color(0xFFF5FBFF) : const Color(0xFF0B1D31),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _showStartScreen
            ? StartScreen(
                key: const ValueKey('start'),
                state: widget.state,
                audio: widget.audio,
              )
            : AnimatedSplashScreen(
                key: const ValueKey('intro'),
                soundOn: widget.state.soundOn,
                onFinished: _finishIntro,
              ),
      ),
    );
  }
}
