import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/audio_service.dart';
import '../services/student_sync_service.dart';

const _lightBackground = 'assets/images/progress_background_light.png';
const _darkBackground = 'assets/images/progress_background_dark.png';
const _lightSync = 'assets/images/Glossy Cobalt Cyan Sync Button-3.png';
const _darkSync = 'assets/images/Glossy dark mode sync button-4.png';
const _lightBack = 'assets/images/Glossy blue back button with arrow-1.png';
const _darkBack = 'assets/images/Glossy dark mode Back button-5.png';

class SyncDataScreen extends StatefulWidget {
  const SyncDataScreen({
    super.key,
    required this.state,
    required this.audio,
  });

  final AppState state;
  final AudioService audio;

  @override
  State<SyncDataScreen> createState() => _SyncDataScreenState();
}

class _SyncDataScreenState extends State<SyncDataScreen> {
  StudentSyncService get sync => widget.state.sync;

  @override
  void initState() {
    super.initState();
    sync.addListener(_refresh);
  }

  @override
  void dispose() {
    sync.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _syncNow() async {
    if (sync.phase == SyncPhase.syncing) return;
    widget.audio.effect('tap');
    await sync.syncNow();
    if (!mounted) return;
    final message = sync.phase == SyncPhase.error
        ? (sync.lastError ?? 'Could not sync data. Please try again.')
        : sync.configured
            ? 'Learner data is up to date.'
            : 'Online sync is not configured. Progress remains on this device.';
    _showMessage(message);
  }

  void _back() {
    widget.audio.effect('tap');
    Navigator.of(context).pop();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _statusTitle => switch (sync.phase) {
        SyncPhase.syncing => 'Syncing progress',
        SyncPhase.error => 'Sync needs attention',
        SyncPhase.pending => 'Progress is waiting to sync',
        SyncPhase.local => 'Progress is saved locally',
        SyncPhase.synced => 'Progress is synced',
      };

  String get _statusDetail {
    final date = sync.lastSyncedAt;
    if (date != null) return 'Last synced: ${_formatDate(date)}';
    if (!sync.configured) return 'Online sync is not configured';
    return 'Tap Sync now to save your latest progress';
  }

  String _formatDate(DateTime value) {
    final date = value.toLocal();
    final now = DateTime.now();
    final today =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour < 12 ? 'AM' : 'PM';
    if (today) return 'Today, $hour:$minute $suffix';
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}, '
        '$hour:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final dark = !widget.state.lightMode;
    final foreground = dark ? Colors.white : const Color(0xFF071B58);
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF020D34) : const Color(0xFFEAF6FF),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            dark ? _darkBackground : _lightBackground,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.clamp(320.0, 720.0);
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          Text(
                            'Sync Data',
                            style: TextStyle(
                              color: foreground,
                              fontSize: width < 440 ? 40 : 52,
                              fontWeight: FontWeight.w900,
                              shadows: dark
                                  ? const [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _StatusPanel(
                            dark: dark,
                            phase: sync.phase,
                            title: _statusTitle,
                            detail: _statusDetail,
                          ),
                          if (sync.learnerId != null) ...[
                            const SizedBox(height: 12),
                            _Panel(
                              dark: dark,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Learner ID', style: TextStyle(
                                    color: foreground, fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  )),
                                  const SizedBox(height: 4),
                                  SelectableText(sync.learnerId!, style: TextStyle(
                                    color: foreground, fontSize: 14,
                                  )),
                                  const SizedBox(height: 4),
                                  Text('Share this ID with your teacher to join your class.',
                                    style: TextStyle(color: foreground, fontSize: 14)),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          _ImageButton(
                            label: 'Sync now',
                            asset: dark ? _darkSync : _lightSync,
                            onTap: sync.phase == SyncPhase.syncing
                                ? null
                                : _syncNow,
                            width: width * .76,
                          ),
                          const SizedBox(height: 14),
                          _Panel(
                            dark: dark,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'What gets synced',
                                  style: TextStyle(
                                    color: foreground,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final item in const [
                                  (Icons.person_rounded, 'Profile'),
                                  (
                                    Icons.query_stats_rounded,
                                    'Answers and scores'
                                  ),
                                  (
                                    Icons.workspace_premium_rounded,
                                    'Achievements'
                                  ),
                                  (Icons.layers_rounded, 'Sessions'),
                                  (Icons.history_rounded, 'Mistakes'),
                                ])
                                  _SyncItem(
                                    dark: dark,
                                    icon: item.$1,
                                    label: item.$2,
                                    foreground: foreground,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _ImageButton(
                            label: 'Back',
                            asset: dark ? _darkBack : _lightBack,
                            onTap: _back,
                            width: width * .72,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.dark,
    required this.phase,
    required this.title,
    required this.detail,
  });

  final bool dark;
  final SyncPhase phase;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final error = phase == SyncPhase.error;
    return _Panel(
      dark: dark,
      child: Column(
        children: [
          Icon(
            error ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
            size: 86,
            color: error ? Colors.orangeAccent : const Color(0xFF31C947),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? Colors.white : const Color(0xFF08483B),
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? const Color(0xFF8BF5FF) : const Color(0xFF476C98),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (phase == SyncPhase.syncing) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(color: Color(0xFF36EDFF)),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.dark, required this.child});

  final bool dark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xB20A2B58)
            : Colors.white.withValues(alpha: .74),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dark ? const Color(0xFF72F5FF) : Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: dark ? const Color(0x5537E7FF) : const Color(0x220052A3),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SyncItem extends StatelessWidget {
  const _SyncItem({
    required this.dark,
    required this.icon,
    required this.label,
    required this.foreground,
  });

  final bool dark;
  final IconData icon;
  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: foreground.withValues(alpha: .2)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  const Color(0xFFA7FFDA).withValues(alpha: dark ? .95 : .72),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF00A66A), size: 27),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: foreground, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageButton extends StatefulWidget {
  const _ImageButton({
    required this.label,
    required this.asset,
    required this.onTap,
    required this.width,
  });

  final String label;
  final String asset;
  final VoidCallback? onTap;
  final double width;

  @override
  State<_ImageButton> createState() => _ImageButtonState();
}

class _ImageButtonState extends State<_ImageButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed ? 1.07 : 1,
        duration: const Duration(milliseconds: 140),
        curve: _pressed ? Curves.easeOutBack : Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: widget.onTap == null ? .6 : 1,
          duration: const Duration(milliseconds: 140),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: widget.onTap == null ? null : _setPressed,
              borderRadius: BorderRadius.circular(60),
              child: Image.asset(
                widget.asset,
                width: widget.width,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
