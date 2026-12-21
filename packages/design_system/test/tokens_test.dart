import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';

void main() {
  test('breakpoints are in increasing order', () {
    const widths = [
      Breakpoints.tiny,
      Breakpoints.xSmall,
      Breakpoints.small,
      Breakpoints.compact,
      Breakpoints.medium,
      Breakpoints.wide,
    ];
    expect([...widths]..sort(), widths);
  });

  test('radii match the web app', () {
    expect(Radii.card, 22);
    expect(Radii.sheet, 24);
  });
}
