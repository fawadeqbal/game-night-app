set -x
O=/tmp/out; P=dev.fawadiqbal.game_night
T() { timeout 60 "$@"; }
timeout 20 adb shell settings put global hide_error_dialogs 1; sleep 15
date; timeout 150 adb install -r /tmp/apk/*.apk; date; T adb shell wm size
(timeout 400 adb logcat | grep -iE 'flutter|impeller|game_night|DEBUG|AndroidRuntime' > $O/live.txt) &
for g in ${GAMES:-ludo}; do
  g=${g%%.*}
  T adb shell am force-stop $P
  T adb shell "am start -n $P/.MainActivity -a android.intent.action.VIEW -d 'https://gamenight.fawadiqbal.dev/offline/$g'"
  s() { date; timeout 30 adb exec-out screencap -p > $O/$g-$1.png; }
  sleep 25; s 0-setup; T adb shell input tap 540 2203; sleep 10; s 1-start
  [ $g = carrom ] && continue
  T adb shell input tap 540 2190; sleep 9; s 2-after; T adb shell input tap 540 2190; sleep 9; s 3-after
done
T adb logcat -d | grep -iE 'flutter|impeller' | tail -60 > $O/flutter.txt
timeout 20 adb emu kill
