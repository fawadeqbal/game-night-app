import 'dart:math' as math;
import 'dart:ui';

/// CSS `color-mix(in srgb, a amountOfA%, b)`, premultiplied like CSS.
Color mixSrgb(Color a, Color b, double amountOfA) {
  assert(amountOfA >= 0 && amountOfA <= 1, 'amountOfA is a fraction');
  final wa = a.a * amountOfA;
  final wb = b.a * (1 - amountOfA);
  final alpha = wa + wb;
  if (alpha == 0) return const Color(0x00000000);
  return Color.from(
    alpha: alpha,
    red: (a.r * wa + b.r * wb) / alpha,
    green: (a.g * wa + b.g * wb) / alpha,
    blue: (a.b * wa + b.b * wb) / alpha,
  );
}

/// CSS `color-mix(in oklab, a amountOfA%, b)`: [amountOfA] of [a] and the
/// rest of [b], mixed in OKLab like the web app, not as an sRGB blend
/// (which would make every tint visibly off). See-through colours are
/// mixed premultiplied, as CSS Color 4 specifies.
Color mixOklab(Color a, Color b, double amountOfA) {
  assert(amountOfA >= 0 && amountOfA <= 1, 'amountOfA is a fraction');
  final la = _Lab.from(a);
  final lb = _Lab.from(b);
  final t = amountOfA;
  final wa = a.a * t;
  final wb = b.a * (1 - t);
  final alpha = wa + wb;
  if (alpha == 0) return const Color(0x00000000);
  return _Lab(
    (la.l * wa + lb.l * wb) / alpha,
    (la.a * wa + lb.a * wb) / alpha,
    (la.b * wa + lb.b * wb) / alpha,
  ).toColor(alpha);
}

/// A colour in OKLab (Björn Ottosson, as used by CSS Color 4).
final class _Lab {
  const _Lab(this.l, this.a, this.b);

  factory _Lab.from(Color c) {
    final r = _toLinear(c.r);
    final g = _toLinear(c.g);
    final b = _toLinear(c.b);
    final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return _Lab(
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    );
  }

  final double l;
  final double a;
  final double b;

  Color toColor(double alpha) {
    final l_ = l + 0.3963377774 * a + 0.2158037573 * b;
    final m_ = l - 0.1055613458 * a - 0.0638541728 * b;
    final s_ = l - 0.0894841775 * a - 1.2914855480 * b;
    final l3 = l_ * l_ * l_;
    final m3 = m_ * m_ * m_;
    final s3 = s_ * s_ * s_;
    return Color.from(
      alpha: alpha,
      red: _toGamma(4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3),
      green: _toGamma(
        -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
      ),
      blue: _toGamma(
        -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3,
      ),
    );
  }
}

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toGamma(double c) {
  final v = c <= 0.0031308
      ? 12.92 * c
      : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;
  return v.clamp(0, 1);
}
