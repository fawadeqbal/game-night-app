import 'package:flutter/widgets.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';

/// Shows who [userId] is. The player's own id shows their own profile.
void openPlayer(BuildContext context, String userId) =>
    AppNavigation.of(context).open(AppScreen.player.location(userId));
