import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/app_state.dart';
import '../../../services/audio_service.dart';
import '../../../widgets/session_stage_progress.dart';

const _navy = Color(0xFF06175B);
const _blue = Color(0xFF075EFF);
const _cyan = Color(0xFF10D9F3);
const _panel = Color(0xEFFFFFFF);

class ActualizeScreen extends StatefulWidget {
  const ActualizeScreen({
    super.key,
    required this.state,
    required this.audio,
  });

  final AppState state;
  final AudioService audio;

  @override
  State<ActualizeScreen> createState() => _ActualizeScreenState();
}

class _ActualizeScreenState extends State<ActualizeScreen>
    with TickerProviderStateMixin {
  static const _savedObjectsKey = 'session1_actualize_recorded_objects';
  static const _completeKey = 'session1_actualize_complete';

  static const objects = <_LabObject>[
    _LabObject(
      name: 'Cube',
      asset: 'assets/images/simulation_object_cube.png',
      shape: 'Regular cube',
      mass: 216,
      volume: 80,
      method: 's³ = 4.31³ ≈ 80 cm³',
    ),
    _LabObject(
      name: 'Cylinder',
      asset: 'assets/images/simulation_object_cylinder.png',
      shape: 'Regular cylinder',
      mass: 189,
      volume: 70,
      method: 'πr²h = π(2.50²)(3.56) ≈ 70 cm³',
    ),
    _LabObject(
      name: 'Iron Sphere',
      asset: 'assets/images/simulation_object_sphere.png',
      shape: 'Regular sphere',
      mass: 468,
      volume: 60,
      method: '4/3 πr³ = 4/3 π(2.43³) ≈ 60 cm³',
    ),
    _LabObject(
      name: 'Irregular Object',
      asset: 'assets/images/Pale gray jagged rock.png',
      shape: 'Irregular solid',
      mass: 132,
      volume: 55,
      method: '115 mL − 60 mL = 55 cm³',
      displacement: true,
      initialWater: 60,
    ),
    _LabObject(
      name: 'Rock',
      asset: 'assets/images/simulation_object_rock.png',
      shape: 'Irregular solid',
      mass: 176,
      volume: 80,
      method: '140 mL − 60 mL = 80 cm³',
      displacement: true,
      initialWater: 60,
    ),
  ];

  late final AnimationController _pulse;
  late final AnimationController _volumeAnimation;
  final Set<int> _recorded = <int>{};
  int _selected = 4;
  bool _started = false;
  bool _massMeasured = false;
  bool _volumeMeasured = false;
  bool _completed = false;
  bool _loading = true;
  double _rotation = 0;
  double _zoom = 1;
  double _blockMass = 100;
  double _blockVolume = 100;
  String _language = 'English';

  _LabObject get object => objects[_selected];
  bool get _readyToRecord => _massMeasured && _volumeMeasured;
  double get _density => object.mass / object.volume;
  double get _blockDensity => _blockMass / _blockVolume;

  String _tr(String english, String tagalog, String bisaya) {
    switch (_language) {
      case 'Tagalog':
        return tagalog;
      case 'Bisaya':
        return bisaya;
      default:
        return english;
    }
  }

  String _objectName(_LabObject item) {
    switch (item.name) {
      case 'Cube':
        return _tr('Cube', 'Kubo', 'Kubo');
      case 'Cylinder':
        return _tr('Cylinder', 'Silindro', 'Silindro');
      case 'Iron Sphere':
        return _tr('Iron Sphere', 'Bakal na Globo', 'Puthaw nga Globo');
      case 'Irregular Object':
        return _tr(
          'Irregular Object',
          'Di-regular na Bagay',
          'Dili Regular nga Butang',
        );
      default:
        return _tr('Rock', 'Bato', 'Bato');
    }
  }

  String _objectShape(_LabObject item) {
    if (item.shape == 'Irregular solid') {
      return _tr(
          'Irregular solid', 'Di-regular na solido', 'Dili regular nga solido');
    }
    if (item.name == 'Cube') {
      return _tr('Regular cube', 'Regular na kubo', 'Regular nga kubo');
    }
    if (item.name == 'Cylinder') {
      return _tr(
          'Regular cylinder', 'Regular na silindro', 'Regular nga silindro');
    }
    return _tr('Regular sphere', 'Regular na globo', 'Regular nga globo');
  }

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
      lowerBound: .92,
      upperBound: 1.06,
    )..repeat(reverse: true);
    _volumeAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList(_savedObjectsKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _recorded.addAll(values.map(int.tryParse).whereType<int>().where(
            (index) => index >= 0 && index < objects.length,
          ));
      _completed = prefs.getBool(_completeKey) ?? false;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _volumeAnimation.dispose();
    super.dispose();
  }

  void _tap() => widget.audio.effect('tap');

  void _start() {
    _tap();
    setState(() => _started = true);
  }

  void _selectObject(int index) {
    _tap();
    _volumeAnimation.reset();
    setState(() {
      _selected = index;
      _massMeasured = _recorded.contains(index);
      _volumeMeasured = _recorded.contains(index);
      _rotation = 0;
      _zoom = 1;
    });
  }

  void _resetObject() {
    _tap();
    _volumeAnimation.reset();
    setState(() {
      _rotation = 0;
      _zoom = 1;
      if (!_recorded.contains(_selected)) {
        _massMeasured = false;
        _volumeMeasured = false;
      }
    });
  }

  void _measureMass() {
    _tap();
    setState(() => _massMeasured = true);
  }

  void _measureVolume() {
    _tap();
    _volumeAnimation.forward(from: 0);
    setState(() => _volumeMeasured = true);
  }

  Future<void> _recordMeasurement() async {
    if (!_readyToRecord) return;
    _tap();
    setState(() => _recorded.add(_selected));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _savedObjectsKey,
      _recorded.map((index) => '$index').toList()..sort(),
    );
    if (!mounted || _recorded.length == objects.length) return;
    final next = List<int>.generate(objects.length, (index) => index)
        .firstWhere((index) => !_recorded.contains(index));
    _selectObject(next);
  }

  Future<void> _submit() async {
    if (_recorded.length != objects.length) return;
    _tap();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completeKey, true);
    await widget.state.saveConceptStep(1, 4);
    await SessionStageProgress.complete(1, 'actualize', state: widget.state);
    if (!mounted) return;
    setState(() => _completed = true);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF24AF5B)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_tr(
                'ACTUALIZE complete!',
                'Kumpleto na ang ACTUALIZE!',
                'Kompleto na ang ACTUALIZE!',
              )),
            ),
          ],
        ),
        content: Text(
          _tr(
            'You measured all five objects and calculated each density.',
            'Nasukat mo ang limang bagay at nakuwenta ang bawat densidad.',
            'Nasukod nimo ang lima ka butang ug nakalkula ang matag densidad.',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_tr('Done', 'Tapos', 'Human')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = widget.state.lightMode
        ? 'assets/images/light_mode_background.png'
        : 'assets/images/dark_mode_background.png';
    return Scaffold(
      backgroundColor: widget.state.lightMode
          ? const Color(0xFFEAFBFF)
          : const Color(0xFF03164B),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(background, fit: BoxFit.cover),
          SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      const designWidth = 980.0;
                      final availableWidth =
                          math.max(0.0, constraints.maxWidth - 20);
                      final scale = math.min(1.0, availableWidth / designWidth);
                      final viewportHeight = math.max(
                        0.0,
                        constraints.maxHeight - 20,
                      );
                      final designHeight =
                          scale > 0 ? viewportHeight / scale : 0.0;
                      return Center(
                        child: SizedBox(
                          width: designWidth * scale,
                          height: viewportHeight,
                          child: FittedBox(
                            fit: BoxFit.fill,
                            child: SizedBox(
                              width: designWidth,
                              height: designHeight,
                              child: _actualizeCanvas(),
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

  Widget _actualizeCanvas() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _header(),
                const SizedBox(height: 8),
                _sessionBadge(),
                const SizedBox(height: 8),
                _progressBadge(),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                final extra = math.max(0.0, constraints.maxHeight - 1050);
                return SingleChildScrollView(
                  child: Column(children: [
                    _titleCard(),
                    const SizedBox(height: 12),
                    IgnorePointer(
                      ignoring: !_started,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity:
                            _started ? 1 : (widget.state.lightMode ? .82 : .96),
                        child: _workspace(height: 420 + extra * .58),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _objectPicker(height: 170 + extra * .14),
                    const SizedBox(height: 12),
                    _activityLog(height: 110 + extra * .24),
                    const SizedBox(height: 12),
                    _neutralDensityLab(),
                  ]),
                );
              }),
            ),
            const SizedBox(height: 8),
            _bottomActionBar(),
            const SizedBox(height: 8),
          ],
        ),
      );

  Widget _header() => Row(
        children: [
          _SquareButton(
            icon: Icons.arrow_back_rounded,
            iconColor: widget.state.lightMode ? _navy : Colors.white,
            label: _tr('Back', 'Bumalik', 'Balik'),
            onTap: () {
              _tap();
              Navigator.maybePop(context);
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 66,
              decoration: _blueDecoration(32),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.science_rounded, color: Colors.white, size: 34),
                  SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ACTUALIZE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          _languageButton(),
        ],
      );

  Widget _languageButton() => PopupMenuButton<String>(
        tooltip: _tr('Language', 'Wika', 'Pinulongan'),
        initialValue: _language,
        onSelected: (value) {
          _tap();
          setState(() => _language = value);
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'English', child: Text('English')),
          PopupMenuItem(value: 'Tagalog', child: Text('Tagalog')),
          PopupMenuItem(value: 'Bisaya', child: Text('Bisaya')),
        ],
        child: Container(
          width: 178,
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: _whiteDecoration(28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/Glossy globe with E, T, and B.png',
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _language,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: _navy),
            ],
          ),
        ),
      );

  Widget _sessionBadge() => Container(
        width: 230,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFC9F8FF)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _cyan, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x6600CFEF),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          _tr('Session 1', 'Sesyon 1', 'Sesyon 1'),
          style: const TextStyle(
            color: _navy,
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
      );

  Widget _progressBadge() => Container(
        width: 270,
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: _whiteDecoration(36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${math.min(_recorded.length + 1, 5)} / 5',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 10,
              child: Row(
                children: List.generate(
                  5,
                  (index) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color:
                            index < _recorded.length ? _blue : Colors.blue[100],
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _titleCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: _whiteDecoration(26),
        child: Row(
          children: [
            const Icon(Icons.water_drop_rounded,
                color: Color(0xFF06AEE8), size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr(
                      'Measure the Objects',
                      'Sukatin ang mga Bagay',
                      'Sukda ang mga Butang',
                    ),
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _tr(
                      'Select an object. Measure its mass, volume, and shape.',
                      'Pumili ng bagay. Sukatin ang masa, bolyum, at hugis nito.',
                      'Pagpili og butang. Sukda ang masa, bolyum, ug porma niini.',
                    ),
                    style: const TextStyle(color: _navy, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _objectPicker({required double height}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _whiteDecoration(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.view_in_ar_rounded, color: _blue),
                const SizedBox(width: 8),
                Text(
                    _tr('Select an Object', 'Pumili ng Bagay',
                        'Pagpili og Butang'),
                    style: const TextStyle(
                        color: _navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: height,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: objects.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) {
                  final item = objects[index];
                  final selected = index == _selected;
                  final recorded = _recorded.contains(index);
                  return Semantics(
                    button: true,
                    selected: selected,
                    label:
                        '${_tr('Select', 'Piliin', 'Pilia')} ${_objectName(item)}',
                    child: InkWell(
                      onTap: () => _selectObject(index),
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 168,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFDAF8FF)
                              : Colors.white70,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: selected ? _blue : _cyan,
                              width: selected ? 3 : 1.5),
                          boxShadow: selected
                              ? [
                                  const BoxShadow(
                                      color: Color(0x5500CFFF), blurRadius: 10)
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Expanded(
                                child: Image.asset(item.asset,
                                    fit: BoxFit.contain)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (recorded)
                                  const Icon(Icons.check_circle,
                                      color: Color(0xFF27AE60), size: 16),
                                if (recorded) const SizedBox(width: 3),
                                Flexible(
                                  child: Text(_objectName(item),
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: _navy,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ],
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

  Widget _workspace({required double height}) => LayoutBuilder(
        builder: (context, constraints) {
          final visualExtra = math.max(0.0, height - 420);
          final balance = _massBalance(visualExtra: visualExtra);
          final volume = _volumeTool(visualExtra: visualExtra);
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: _whiteDecoration(26),
            child: Column(
              children: [
                _objectControls(),
                const SizedBox(height: 10),
                SizedBox(
                  height: height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 34, child: balance),
                      const SizedBox(width: 12),
                      Expanded(flex: 27, child: volume),
                      const SizedBox(width: 12),
                      Expanded(flex: 39, child: _densityCard()),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _objectControls() => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          _ToolButton(
              icon: Icons.rotate_right_rounded,
              label: _tr('Rotate', 'Ikutin', 'Tuyoka'),
              onTap: () => setState(() => _rotation += math.pi / 4)),
          _ToolButton(
              icon: Icons.zoom_in_rounded,
              label: _tr('Zoom In', 'Palakihin', 'Padakoa'),
              onTap: () => setState(() => _zoom = math.min(1.45, _zoom + .15))),
          _ToolButton(
              icon: Icons.zoom_out_rounded,
              label: _tr('Zoom Out', 'Paliitin', 'Pagamaya'),
              onTap: () => setState(() => _zoom = math.max(.7, _zoom - .15))),
          _ToolButton(
              icon: Icons.restart_alt_rounded,
              label: _tr(
                  'Reset Object', 'I-reset ang Bagay', 'I-reset ang Butang'),
              onTap: _resetObject),
        ],
      );

  Widget _draggableObject({double size = 105}) => Draggable<int>(
        data: _selected,
        feedback: Material(
          color: Colors.transparent,
          child: Image.asset(object.asset,
              width: size, height: size, fit: BoxFit.contain),
        ),
        childWhenDragging: SizedBox(width: size, height: size),
        child: Transform.rotate(
          angle: _rotation,
          child: Transform.scale(
            scale: _zoom,
            child: Image.asset(object.asset,
                width: size, height: size, fit: BoxFit.contain),
          ),
        ),
      );

  Widget _massBalance({required double visualExtra}) => _InstrumentCard(
        title: _tr(
          'Digital Mass Balance',
          'Digital na Timbangan ng Masa',
          'Digital nga Timbangan sa Masa',
        ),
        icon: Icons.monitor_weight_rounded,
        child: Column(
          children: [
            Text(
              _tr(
                'Drag the object onto the platform.',
                'I-drag ang bagay papunta sa plataporma.',
                'I-drag ang butang ngadto sa plataporma.',
              ),
              style: const TextStyle(color: _navy),
            ),
            const SizedBox(height: 6),
            DragTarget<int>(
              onWillAcceptWithDetails: (_) => true,
              onAcceptWithDetails: (_) => _measureMass(),
              builder: (context, candidates, rejected) => AnimatedScale(
                scale: candidates.isNotEmpty ? 1.04 : 1,
                duration: const Duration(milliseconds: 150),
                child: SizedBox(
                  height: 215 + visualExtra * .75,
                  width: double.infinity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        bottom: 0,
                        child: Image.asset(
                          'assets/images/simulation_scale_light.png',
                          height: 125 + visualExtra * .48,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        bottom: 80 + visualExtra * .30,
                        child: _draggableObject(size: 100 + visualExtra * .28),
                      ),
                      Positioned(
                        bottom: 30 + visualExtra * .10,
                        child: SizedBox(
                          width: 118,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _massMeasured
                                  ? '${(object.mass / 1000).toStringAsFixed(3)} kg'
                                  : '— kg',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _cyan,
                                fontSize: 22,
                                height: 1,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            TextButton.icon(
                onPressed: _measureMass,
                icon: const Icon(Icons.touch_app_rounded),
                label: Text(
                    _tr('Measure Mass', 'Sukatin ang Masa', 'Sukda ang Masa'))),
          ],
        ),
      );

  Widget _volumeTool({required double visualExtra}) => _InstrumentCard(
        title: object.displacement
            ? _tr('Water Displacement', 'Pag-aalis ng Tubig',
                'Pagbalhin sa Tubig')
            : _tr('Geometric Volume', 'Heometrikong Bolyum',
                'Heometrikong Bolyum'),
        icon: object.displacement
            ? Icons.water_rounded
            : Icons.straighten_rounded,
        child: Column(
          children: [
            SizedBox(
              height: 205 + visualExtra * .75,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 205,
                  height: 205,
                  child: object.displacement
                      ? _displacementCylinder()
                      : _geometricMeasure(),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _volumeMeasured
                  ? object.method
                  : object.displacement
                      ? _tr(
                          'Measure the water-level change.',
                          'Sukatin ang pagbabago sa antas ng tubig.',
                          'Sukda ang kausaban sa lebel sa tubig.',
                        )
                      : _tr(
                          'Measure the required dimensions.',
                          'Sukatin ang kinakailangang mga sukat.',
                          'Sukda ang gikinahanglang mga dimensyon.',
                        ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _measureVolume,
              icon: const Icon(Icons.science_rounded),
              label: Text(_volumeMeasured
                  ? '${object.volume.toStringAsFixed(0)} cm³ recorded'
                  : _tr('Measure Volume', 'Sukatin ang Bolyum',
                      'Sukda ang Bolyum')),
            ),
          ],
        ),
      );

  Widget _geometricMeasure() => Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
              left: 12,
              right: 12,
              bottom: 22,
              child: Divider(color: _blue, thickness: 3)),
          AnimatedBuilder(
            animation: _volumeAnimation,
            builder: (_, child) => Transform.scale(
                scale: .85 + _volumeAnimation.value * .15, child: child),
            child: Image.asset(object.asset,
                width: 125, height: 125, fit: BoxFit.contain),
          ),
          const Positioned(
              left: 12,
              bottom: 12,
              child: Text('0 cm',
                  style: TextStyle(color: _navy, fontWeight: FontWeight.bold))),
          Positioned(
              right: 12,
              bottom: 12,
              child: Text('${object.volume.toStringAsFixed(0)} cm³',
                  style: const TextStyle(
                      color: _navy, fontWeight: FontWeight.bold))),
        ],
      );

  Widget _displacementCylinder() => AnimatedBuilder(
        animation: _volumeAnimation,
        builder: (context, _) {
          final initial = object.initialWater / 200;
          final finalLevel = (object.initialWater + object.volume) / 200;
          final level =
              initial + (finalLevel - initial) * _volumeAnimation.value;
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 28,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                    bottom: Radius.circular(13),
                  ),
                  child: SizedBox(
                    width: 52,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          width: 52,
                          height: 146 * level,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xAA45D8FF),
                                Color(0xCC078BEB),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: math.max(0.0, 146 * level - 3),
                          child: Container(
                            width: 52,
                            height: 6,
                            decoration: BoxDecoration(
                              color: const Color(0xCC74E8FF),
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: const Color(0xFF00A9EA),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_volumeAnimation.value > .25)
                Positioned(
                  bottom: 31,
                  child: Opacity(
                    opacity: ((_volumeAnimation.value - .25) / .75).clamp(0, 1),
                    child: Image.asset(object.asset,
                        width: 42, height: 42, fit: BoxFit.contain),
                  ),
                ),
              Image.asset('assets/images/simulation_graduated_cylinder.png',
                  height: 200, fit: BoxFit.contain),
              Positioned(
                right: 4,
                top: 10,
                child: Text('${(level * 200).round()} mL',
                    style: const TextStyle(
                        color: _blue, fontWeight: FontWeight.w900)),
              ),
            ],
          );
        },
      );

  Widget _densityCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _whiteDecoration(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.calculate_rounded, color: _blue, size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                      _tr('Density Calculator', 'Kalkulador ng Densidad',
                          'Kalkulador sa Densidad'),
                      style: const TextStyle(
                          color: _navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _ValueTile(
                      label: _tr('Mass (m)', 'Masa (m)', 'Masa (m)'),
                      value: _massMeasured
                          ? '${object.mass.toStringAsFixed(0)} g'
                          : _tr('Measure first', 'Sukatin muna', 'Sukda una'))),
              const SizedBox(width: 8),
              Expanded(
                  child: _ValueTile(
                      label: _tr('Volume (V)', 'Bolyum (V)', 'Bolyum (V)'),
                      value: _volumeMeasured
                          ? '${object.volume.toStringAsFixed(0)} cm³'
                          : _tr('Measure first', 'Sukatin muna', 'Sukda una')))
            ]),
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: _readyToRecord
                      ? const Color(0xFFC9FAFF)
                      : const Color(0xFFE7EEF5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: _readyToRecord ? _cyan : Colors.blueGrey.shade200,
                      width: 2)),
              child: Text(
                _readyToRecord
                    ? 'ρ = m ÷ V = ${object.mass.toStringAsFixed(0)} ÷ ${object.volume.toStringAsFixed(0)} = ${_density.toStringAsFixed(2)} g/cm³'
                    : _tr(
                        'Density appears after valid mass and volume measurements.',
                        'Lalabas ang densidad matapos ang wastong pagsukat ng masa at bolyum.',
                        'Mogawas ang densidad human sa hustong pagsukod sa masa ug bolyum.',
                      ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _navy, fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _readyToRecord ? _recordMeasurement : null,
                icon: Icon(_recorded.contains(_selected)
                    ? Icons.check_circle_rounded
                    : Icons.playlist_add_check_rounded),
                label: Text(_recorded.contains(_selected)
                    ? _tr('Measurement Recorded', 'Naitala ang Pagsukat',
                        'Natala ang Pagsukod')
                    : _tr('Record Measurement', 'Itala ang Pagsukat',
                        'Itala ang Pagsukod')),
              ),
            ),
          ],
        ),
      );

  Widget _activityLog({required double height}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _whiteDecoration(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.assignment_rounded, color: _blue),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      _tr(
                        'Activity Log: Recorded Measurements',
                        'Talaan ng Gawain: Mga Naitalang Pagsukat',
                        'Talaan sa Kalihokan: Nataalang mga Pagsukod',
                      ),
                      style: const TextStyle(
                          color: _navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900)))
            ]),
            const SizedBox(height: 10),
            if (_recorded.isEmpty)
              SizedBox(
                  height: height,
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                          child: Text(
                              _tr(
                                'No measurements recorded yet.',
                                'Wala pang naitalang pagsukat.',
                                'Wala pay nataalang pagsukod.',
                              ),
                              style: const TextStyle(color: _navy)))))
            else
              SizedBox(
                  height: height,
                  child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor:
                              WidgetStateProperty.all(const Color(0xFFB8EEFF)),
                          columns: [
                            DataColumn(
                                label: Text(_tr('Object', 'Bagay', 'Butang'))),
                            DataColumn(
                                label: Text(_tr('Shape', 'Hugis', 'Porma'))),
                            DataColumn(
                                label: Text(
                                    _tr('Mass (g)', 'Masa (g)', 'Masa (g)'))),
                            DataColumn(
                                label: Text(_tr('Volume (cm³)', 'Bolyum (cm³)',
                                    'Bolyum (cm³)'))),
                            DataColumn(
                                label: Text(
                                    _tr('Density', 'Densidad', 'Densidad')))
                          ],
                          rows: (_recorded.toList()..sort()).map((index) {
                            final item = objects[index];
                            return DataRow(
                              cells: [
                                DataCell(Text(_objectName(item))),
                                DataCell(Text(_objectShape(item))),
                                DataCell(Text(item.mass.toStringAsFixed(0))),
                                DataCell(Text(item.volume.toStringAsFixed(0))),
                                DataCell(Text(
                                  (item.mass / item.volume).toStringAsFixed(2),
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ))),
          ],
        ),
      );

  Widget _neutralDensityLab() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _whiteDecoration(24),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          leading: const Icon(Icons.view_in_ar_rounded, color: _cyan, size: 40),
          title: Text(
              _tr(
                'Adjustable Neutral-Density Block',
                'Naaayos na Neutral-Density Block',
                'Ma-adjust nga Neutral-Density Block',
              ),
              style:
                  const TextStyle(color: _navy, fontWeight: FontWeight.w900)),
          subtitle: Text(
              _tr(
                'Change mass or volume and observe the density.',
                'Baguhin ang masa o bolyum at obserbahan ang densidad.',
                'Usba ang masa o bolyum ug obserbahi ang densidad.',
              ),
              style: const TextStyle(color: _navy)),
          children: [
            const Divider(),
            _NeutralTank(density: _blockDensity),
            Text(
                '${_tr('Density', 'Densidad', 'Densidad')}: ${_blockDensity.toStringAsFixed(2)} g/cm³ • ${_blockBehavior()}',
                style: const TextStyle(
                    color: _navy, fontSize: 17, fontWeight: FontWeight.w900)),
            _LabeledSlider(
                label: _tr('Mass', 'Masa', 'Masa'),
                value: _blockMass,
                min: 40,
                max: 180,
                unit: 'g',
                onChanged: (value) => setState(() => _blockMass = value)),
            _LabeledSlider(
                label: _tr('Volume', 'Bolyum', 'Bolyum'),
                value: _blockVolume,
                min: 40,
                max: 180,
                unit: 'cm³',
                onChanged: (value) => setState(() => _blockVolume = value)),
          ],
        ),
      );

  String _blockBehavior() {
    if ((_blockDensity - 1).abs() <= .05) {
      return _tr('neutral suspension', 'neutral na pagkakalutang',
          'neutral nga paglutaw');
    }
    return _blockDensity < 1
        ? _tr('floats', 'lumulutang', 'molutaw')
        : _tr('sinks', 'lumulubog', 'molubog');
  }

  Widget _submitButton() {
    final ready = _recorded.length == objects.length;
    return Column(
      children: [
        if (_completed)
          ScaleTransition(
            scale: _pulse,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF23B45D),
                  borderRadius: BorderRadius.circular(24)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.workspace_premium_rounded,
                    color: Colors.white),
                const SizedBox(width: 8),
                Text(
                    _tr(
                      'ACTUALIZE COMPLETION BADGE',
                      'BADGE NG PAGKUMPLETO SA ACTUALIZE',
                      'BADGE SA PAGKOMPLETO SA ACTUALIZE',
                    ),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w900))
              ]),
            ),
          ),
        _PrimaryButton(
          label: ready
              ? (_completed
                  ? _tr('Measurements Submitted', 'Naisumite ang mga Pagsukat',
                      'Nasumite ang mga Pagsukod')
                  : _tr('Submit Measurements', 'Isumite ang mga Pagsukat',
                      'Isumite ang mga Pagsukod'))
              : '${_tr('Record all', 'Itala ang lahat ng', 'Itala ang tanang')} ${objects.length} ${_tr('objects', 'bagay', 'butang')} (${_recorded.length}/${objects.length})',
          icon: ready ? Icons.check_circle_rounded : Icons.lock_rounded,
          onTap: ready ? _submit : null,
        ),
      ],
    );
  }

  Widget _bottomActionBar() => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 1,
            child: _ImageActionButton(
              asset: widget.state.lightMode
                  ? 'assets/images/Glossy ice-blue reset button-1.png'
                  : 'assets/images/Glowing dark mode reset button.png',
              label: _tr('Reset', 'I-reset', 'I-reset'),
              onTap: _resetObject,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 1,
            child: _started
                ? _submitButton()
                : _ImageActionButton(
                    asset: 'assets/images/quiz_start_button.png',
                    label: _tr('Start Activity', 'Simulan ang Gawain',
                        'Sugdi ang Kalihokan'),
                    onTap: _start,
                  ),
          ),
        ],
      );

  BoxDecoration _whiteDecoration(double radius) => BoxDecoration(
        color: widget.state.lightMode ? _panel : const Color(0xFFF7FCFF),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _cyan, width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x330078B7), blurRadius: 12, offset: Offset(0, 5))
        ],
      );

  BoxDecoration _blueDecoration(double radius) => BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF0CBFE5), Color(0xFF0879C9)]),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x7700C9FF), blurRadius: 12)],
      );
}

class _LabObject {
  const _LabObject(
      {required this.name,
      required this.asset,
      required this.shape,
      required this.mass,
      required this.volume,
      required this.method,
      this.displacement = false,
      this.initialWater = 0});
  final String name;
  final String asset;
  final String shape;
  final double mass;
  final double volume;
  final String method;
  final bool displacement;
  final double initialWater;
}

class _InstrumentCard extends StatelessWidget {
  const _InstrumentCard(
      {required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xBFF4FCFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF72DDF5))),
        child: Column(children: [
          Row(children: [
            Icon(icon, color: _blue),
            const SizedBox(width: 7),
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: _navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w900)))
          ]),
          const SizedBox(height: 8),
          child
        ]),
      );
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: const Color(0xFFE9F8FF),
            borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text(label,
              style:
                  const TextStyle(color: _navy, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          FittedBox(
              child: Text(value,
                  style: const TextStyle(
                      color: _navy, fontWeight: FontWeight.w900)))
        ]),
      );
}

class _ToolButton extends StatelessWidget {
  const _ToolButton(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
      onPressed: onTap, icon: Icon(icon), label: Text(label));
}

class _SquareButton extends StatelessWidget {
  const _SquareButton(
      {required this.icon,
      required this.iconColor,
      required this.label,
      required this.onTap});
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            width: 62,
            height: 66,
            child: Icon(icon, color: iconColor, size: 48),
          ),
        ),
      );
}

class _ImageActionButton extends StatefulWidget {
  const _ImageActionButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ImageActionButton> createState() => _ImageActionButtonState();
}

class _ImageActionButtonState extends State<_ImageActionButton> {
  bool _pressed = false;
  bool _animating = false;

  Future<void> _handleTap() async {
    if (_animating) return;
    _animating = true;
    setState(() => _pressed = true);
    await Future<void>.delayed(const Duration(milliseconds: 110));
    if (!mounted) return;
    setState(() => _pressed = false);
    await Future<void>.delayed(const Duration(milliseconds: 130));
    if (!mounted) return;
    _animating = false;
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        child: InkWell(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(36),
          child: AnimatedScale(
            scale: _pressed ? 0.94 : 1,
            duration: const Duration(milliseconds: 130),
            curve: Curves.easeOutCubic,
            child: AspectRatio(
              aspectRatio: 3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      widget.asset,
                      fit: BoxFit.contain,
                    ),
                  ),
                  ExcludeSemantics(
                    child: Opacity(
                      opacity: 0,
                      child: Text(widget.label),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.icon, this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 62,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: onTap == null
                ? const LinearGradient(
                    colors: [Color(0xFF9BBBD3), Color(0xFF7E9DB5)])
                : const LinearGradient(
                    colors: [Color(0xFF10CFF5), Color(0xFF064DFF)]),
            borderRadius: BorderRadius.circular(31),
            border: Border.all(color: _cyan, width: 2),
            boxShadow: onTap == null
                ? null
                : const [BoxShadow(color: Color(0x6600C8FF), blurRadius: 12)],
          ),
          child: TextButton.icon(
            onPressed: onTap,
            icon: Icon(icon, color: Colors.white, size: 30),
            label: FittedBox(
                child: Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900))),
          ),
        ),
      );
}

class _NeutralTank extends StatelessWidget {
  const _NeutralTank({required this.density});
  final double density;
  @override
  Widget build(BuildContext context) {
    final y = density < .95
        ? 12.0
        : density > 1.05
            ? 92.0
            : 52.0;
    return SizedBox(
      width: 210,
      height: 145,
      child: Stack(
        children: [
          Positioned.fill(
              child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                      color: const Color(0x6633B8FF),
                      border: Border.all(color: _blue, width: 3),
                      borderRadius: BorderRadius.circular(20)))),
          AnimatedPositioned(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              left: 82,
              top: y,
              child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_cyan, _blue]),
                      border: Border.all(color: Colors.white, width: 2),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: const [
                        BoxShadow(color: Color(0x550062FF), blurRadius: 8)
                      ]))),
        ],
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider(
      {required this.label,
      required this.value,
      required this.min,
      required this.max,
      required this.unit,
      required this.onChanged});
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(
            width: 76,
            child: Text(label,
                style: const TextStyle(
                    color: _navy, fontWeight: FontWeight.w800))),
        Expanded(
            child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: 28,
                onChanged: onChanged)),
        SizedBox(
            width: 72,
            child: Text('${value.round()} $unit',
                textAlign: TextAlign.end,
                style:
                    const TextStyle(color: _navy, fontWeight: FontWeight.w800)))
      ]);
}
