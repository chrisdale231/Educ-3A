import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_state.dart';
import 'fluid_ui.dart';
import 'session_access_gate.dart';
import 'session_stage_progress.dart';

class SourceConceptScreen extends StatefulWidget {
  const SourceConceptScreen(
      {super.key,
      required this.sessionNumber,
      required this.state,
      required this.pages,
      this.nextStage,
      this.interactiveBuilder});
  final int sessionNumber;
  final AppState state;
  final List<Map<String, String>> pages;
  final Widget? nextStage;
  final Widget Function(BuildContext context, String language)?
      interactiveBuilder;
  @override
  State<SourceConceptScreen> createState() => _SourceConceptScreenState();
}

class _SourceConceptScreenState extends State<SourceConceptScreen> {
  int page = 0;
  bool saving = false;
  String get language => widget.state.languageCode;
  String tr(String en, String tl, String ceb) => language == 'tl'
      ? tl
      : language == 'ceb'
          ? ceb
          : en;
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_refresh);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved =
        prefs.getInt('session_${widget.sessionNumber}_begin_page') ?? 0;
    if (mounted) setState(() => page = saved.clamp(0, widget.pages.length - 1));
  }

  @override
  void dispose() {
    widget.state.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _next() async {
    if (saving) return;
    if (page < widget.pages.length - 1) {
      setState(() {
        saving = true;
        page++;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('session_${widget.sessionNumber}_begin_page', page);
      await widget.state.saveConceptStep(widget.sessionNumber, page);
      if (mounted) setState(() => saving = false);
      return;
    }
    await SessionStageProgress.complete(widget.sessionNumber, 'begin',
        state: widget.state);
    if (!mounted) return;
    if (widget.nextStage != null) {
      await Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => SessionAccessGate(
                  state: widget.state,
                  sessionNumber: widget.sessionNumber,
                  child: widget.nextStage!)));
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _back() async {
    if (saving || page == 0) return;
    setState(() => page--);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_${widget.sessionNumber}_begin_page', page);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.sync.canOpenSession(widget.sessionNumber)) {
      return lockedSessionScreen(context, widget.sessionNumber,
          accessKnown: widget.state.sync.sessionAccessKnown);
    }
    return Scaffold(
      appBar: AppBar(
          title: Text('SESSION ${widget.sessionNumber} - BEGIN'),
          actions: [
            DropdownButtonHideUnderline(
                child: DropdownButton<String>(
              value: language,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'tl', child: Text('Tagalog')),
                DropdownMenuItem(value: 'ceb', child: Text('Bisaya'))
              ],
              onChanged: (value) {
                if (value != null) widget.state.setLanguage(value);
              },
            )),
            const SizedBox(width: 8)
          ]),
      body: FluidBackdrop(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          LinearProgressIndicator(value: (page + 1) / widget.pages.length),
          const SizedBox(height: 12),
          Text('${page + 1} / ${widget.pages.length}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          FluidCard(
              child: Text(
                  widget.pages[page][language] ?? widget.pages[page]['en']!,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(height: 1.55))),
          if (widget.interactiveBuilder != null) ...[
            const SizedBox(height: 12),
            widget.interactiveBuilder!(context, language),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: page == 0 ? null : _back,
                    child: Text(tr('Back', 'Bumalik', 'Balik')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton(
                    onPressed: saving ? null : _next,
                    child: Text(page == widget.pages.length - 1
                        ? tr('Continue to EVOKE', 'Magpatuloy sa EVOKE',
                            'Padayon sa EVOKE')
                        : tr('Next', 'Susunod', 'Sunod')))),
          ]),
        ]),
      ))),
    );
  }
}
