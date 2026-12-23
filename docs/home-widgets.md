# Widgets on the home screen

The app draws every widget itself, as pictures, with the same pieces and colours as its screens. The phone only shows them, opens the app where they are touched, and runs the clock of a cup.

| Where | What |
|---|---|
| `packages/design_system/lib/src/phone_widgets/` | How they look. `PhoneWidgetLink` marks a part that leads somewhere, `PhoneWidgetClock` room for the phone's own clock. |
| `apps/game/lib/features/phone_widgets/` | What they say, and when that changes by itself (`widgetMoments`), and drawing them off the screen (`WidgetPainter`). |
| `apps/game/lib/app/home_widgets.dart` | What the app asks of a phone. |
| `apps/game/android/.../HomeWidget*.kt`, `WidgetPictures.kt` | Android. |
| `apps/game/ios/HomeWidgets/`, `Runner/HomeWidgets.swift` | iPhone, with three for the Lock Screen that the phone draws itself. |

- A widget is drawn while the app is open and no game is on, and only when something on it changed.
- With each comes what it shows later: the reward after midnight, a clock on the day of a cup, a new season. The phone changes to those without the app.
- Something new, such as an invite, shows once the app was open.
- Change how one looks: raise `_version` in `home_widgets_host.dart` so phones draw it again, and make the pictures of the phone's widget list again with `flutter test --update-goldens test/widget_previews_test.dart` in `apps/widgetbook`.
- On an iPhone the app and its widgets are two programs that share a folder, the app group `group.dev.fawadiqbal.gameNight`. A signature without it leaves the widgets on their first picture. They still open the app.
