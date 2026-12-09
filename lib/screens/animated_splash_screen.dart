import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({
    super.key,
    required this.soundOn,
    required this.onFinished,
  });

  final bool soundOn;
  final VoidCallback onFinished;

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  Timer? _playbackWatchdog;
  bool _finished = false;
  bool _pausedForBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
    _startVideo();
  }

  Future<void> _startVideo() async {
    _playbackWatchdog = Timer(const Duration(seconds: 8), _finish);
    final controller = kIsWeb
        ? VideoPlayerController.networkUrl(Uri.base.resolve(
            'assets/assets/videos/start_animation.mp4?intro=20261209-2'))
        : VideoPlayerController.asset('assets/videos/start_animation.mp4');
    _controller = controller;
    controller.addListener(_onVideoChanged);
    try {
      await controller.initialize();
      if (!mounted || _finished) return;
      await controller.setLooping(false);
      await controller.setVolume(widget.soundOn ? 1 : 0);
      try {
        await controller.play();
      } catch (error) {
        // Chrome/Edge block autoplay with audio until the user interacts.
        // A muted retry still lets the learner see the introduction.
        if (!kIsWeb || !widget.soundOn) rethrow;
        debugPrint('Startup video audio autoplay blocked: $error');
        await controller.setVolume(0);
        await controller.play();
      }
      if (!mounted || _finished) return;
      // A browser can accept play() but still prevent playback. Completion is
      // detected by the listener; this timer only handles a stalled player.
      _playbackWatchdog?.cancel();
      _playbackWatchdog = Timer(
          controller.value.duration + const Duration(seconds: 3), _finish);
      setState(() {});
    } catch (error) {
      debugPrint('Startup video could not play: $error');
      _finish();
    }
  }

  void _onVideoChanged() {
    final controller = _controller;
    if (_finished || controller == null) return;
    final value = controller.value;
    if (value.hasError) {
      _finish();
      return;
    }
    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration - const Duration(milliseconds: 120)) {
      _finish();
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _playbackWatchdog?.cancel();
    _controller?.pause();
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    widget.onFinished();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (_finished || controller == null || !controller.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _pausedForBackground = controller.value.isPlaying;
      controller.pause();
      _playbackWatchdog?.cancel();
    } else if (state == AppLifecycleState.resumed && _pausedForBackground) {
      _pausedForBackground = false;
      controller.play().catchError((Object _) => _finish());
      _playbackWatchdog = Timer(
        controller.value.duration -
            controller.value.position +
            const Duration(seconds: 3),
        _finish,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playbackWatchdog?.cancel();
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_onVideoChanged);
      controller.dispose();
    }
    if (!kIsWeb && !_finished) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: controller != null && controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}
