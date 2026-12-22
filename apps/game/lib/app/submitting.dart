import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';

/// For a form that asks the server something: one try at a time, and what
/// went wrong in words.
mixin Submitting<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// Set while a try runs.
  bool isBusy = false;

  /// What to put above the form, or null.
  String? problem;

  void showProblem(String? text) => setState(() => problem = text);

  /// Runs [action], and says whether it worked. A form that handles some
  /// failure itself returns true for it from [handles].
  Future<bool> submit<T>(
    Future<Result<T>> Function() action, {
    bool Function(Failure failure)? handles,
  }) async {
    if (isBusy) return false;
    final words = AppLocalizations.of(context);
    if (!ref.read(servicesProvider).connectivity.isOnline) {
      showProblem(words.problemOffline);
      return false;
    }
    setState(() {
      isBusy = true;
      problem = null;
    });
    final result = await action();
    if (mounted) {
      setState(() {
        isBusy = false;
        if (result case Err(:final failure)
            when !(handles?.call(failure) ?? false)) {
          problem = words.problem(failure);
        }
      });
    }
    return result.isOk;
  }
}
