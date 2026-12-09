import 'dart:math' as math;

class SessionPhysics {
  static double density(double massGrams, double volumeCm3) {
    if (massGrams <= 0 || volumeCm3 <= 0) {
      throw ArgumentError('Positive mass and volume required');
    }
    return massGrams / volumeCm3;
  }

  static String behavior(double objectDensity, double fluidDensity) {
    if (objectDensity <= 0 || fluidDensity <= 0) {
      throw ArgumentError('Positive densities required');
    }
    if ((objectDensity - fluidDensity).abs() < 0.0001) return 'Suspended';
    return objectDensity < fluidDensity ? 'Floats' : 'Sinks';
  }

  static double displacedVolume(double initialMl, double finalMl) {
    if (initialMl < 0 || finalMl < initialMl) {
      throw ArgumentError('Invalid meniscus readings');
    }
    return finalMl - initialMl;
  }

  static double buoyantForce(
      double fluidDensityGramsPerCm3, double displacedCm3) {
    if (fluidDensityGramsPerCm3 <= 0 || displacedCm3 < 0) {
      throw ArgumentError('Invalid fluid or volume');
    }
    return fluidDensityGramsPerCm3 * 1000 * 9.81 * displacedCm3 / 1000000;
  }

  static double submergedFraction(double objectDensity, double fluidDensity) {
    if (objectDensity <= 0 || fluidDensity <= 0) {
      throw ArgumentError('Positive densities required');
    }
    return math.min(1, objectDensity / fluidDensity);
  }
}
