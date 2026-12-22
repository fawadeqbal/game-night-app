import 'package:game_night/app/home_widgets.dart';

final class FakeHomeWidgets implements HomeWidgets {
  List<PlacedWidget> on = const [];

  /// What each was given last, by its key.
  final shown = <String, List<WidgetPicture>>{};
  int shows = 0;

  @override
  Future<List<PlacedWidget>> placed() async => on;

  @override
  Future<void> show(
    PlacedWidget widget,
    List<WidgetPicture> pictures, {
    required String sign,
  }) async {
    shows++;
    shown[widget.key] = pictures;
  }
}
