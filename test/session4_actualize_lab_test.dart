import 'package:flutter_test/flutter_test.dart';
import 'package:physics_of_fluids/screens/sessions/session4/actualize_screen.dart';
import 'package:physics_of_fluids/widgets/session_physics.dart';

void main() {
  test('each selectable object uses its own measurement configuration', () {
    expect(labObjects.map((o) => o.id).toSet().length, 5);
    for (final object in labObjects) {
      expect(object.mass, greaterThan(0));
      expect(object.volume, greaterThan(0));
      expect(object.density, closeTo(object.mass / object.volume, 0.000001));
      expect(100 + object.volume, lessThanOrEqualTo(500));
    }
    expect(labObjects.first.mass, 170);
    expect(labObjects.first.volume, 200);
    expect(labObjects.first.density, .85);
  });

  test('the same object can float, sink, or remain suspended', () {
    final wood = labObjects.first;
    expect(SessionPhysics.displacedVolume(100, 100 + wood.volume), 200);
    expect(
        SessionPhysics.behavior(wood.density, labFluids[0].density), 'Floats');
    expect(
        SessionPhysics.behavior(wood.density, labFluids[1].density), 'Floats');
    expect(
        SessionPhysics.behavior(wood.density, labFluids[2].density), 'Sinks');
    final cube = labObjects.firstWhere((o) => o.id == 'cube');
    expect(SessionPhysics.behavior(cube.density, labFluids[1].density),
        'Suspended');
    expect(SessionPhysics.submergedFraction(wood.density, 1),
        closeTo(.85, 0.000001));
  });
}
