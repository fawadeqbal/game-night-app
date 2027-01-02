import 'package:material_ui/material_ui.dart';

/// One state of one component. The Widgetbook shows it, and the golden test
/// shoots it on every board in light and dark, so a component added here
/// gets both.
@immutable
final class CatalogEntry {
  const CatalogEntry(
    this.folder,
    this.component,
    this.builder, {
    required this.height,
    this.state = 'Default',
  });

  final String folder;
  final String component;
  final String state;
  final WidgetBuilder builder;

  /// How tall its golden is, on a 390 wide phone.
  final double height;

  /// The golden's file name, such as `results_screen_win`.
  String get slug => '$component $state'
      .replaceAll(' Default', '')
      .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '_');
}
