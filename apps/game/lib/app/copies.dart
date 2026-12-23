import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Something the server knows, as a screen shows it: the copy on this phone,
/// or why there is none.
@immutable
final class CopyView<T> {
  const CopyView({this.value, this.failure, bool? isKnown})
    : isKnown = isKnown ?? value != null;

  final T? value;

  /// Whether there was an answer. It may be that there is no [value], such as
  /// for the club of someone who is in none.
  final bool isKnown;

  /// Why the last ask didn't work. A [value] is still worth showing.
  final Failure? failure;

  /// What was there stays.
  CopyView<T> failed(Failure failure) =>
      CopyView(value: value, failure: failure, isKnown: isKnown);
}

/// The last answers of this visit, by what was asked. A screen that opens
/// again starts with what it showed before, while it asks anew.
final _seenProvider = Provider<Map<Object, CopyView<Object?>>>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return {};
});

mixin _Remembers<T> on Notifier<CopyView<T>> {
  /// What this asks for.
  Object get about;

  CopyView<T> get _start {
    final seen = ref.watch(_seenProvider);
    listenSelf((_, now) {
      if (now.isKnown) {
        seen[about] = CopyView<T>(value: now.value, isKnown: true);
      }
    });
    return switch (seen[about]) {
      final CopyView<T> last => last,
      _ => CopyView<T>(),
    };
  }
}

/// Something a screen keeps asking for while it is open. What was there stays
/// until the next answer. The one way for a screen to follow what the phone
/// keeps no copy of.
abstract class LiveNotifier<T> extends Notifier<CopyView<T>>
    with _Remembers<T> {
  Timer? _next;

  /// Those that ask about one of many add which one.
  @override
  Object get about => runtimeType;

  /// How often. Null asks once, and again when told to.
  Duration? get every => null;

  Future<Result<T>> ask();

  @override
  CopyView<T> build() {
    final start = _start;
    ref.onDispose(() => _next?.cancel());
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      _next = Timer(Duration.zero, refresh);
      return start;
    }
    return start.failed(const NetworkFailure('offline'));
  }

  Future<void> refresh() async {
    _next?.cancel();
    final result = await ask();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => CopyView(value: value, isKnown: true),
      Err(:final failure) => state.failed(failure),
    };
    _next?.cancel();
    if (every case final every?) _next = Timer(every, refresh);
  }
}

/// Shows the copy on this phone at once, and asks the server when a screen
/// opens and when the connection is back. The one way for a screen to follow
/// a [Kept].
final class CopyNotifier<T> extends Notifier<CopyView<T>> with _Remembers<T> {
  CopyNotifier(this._of, this.about);

  @override
  final Object about;

  final Kept<T> Function(Services services) _of;
  late Kept<T> _kept;

  @override
  CopyView<T> build() {
    final start = _start;
    _kept = _of(ref.watch(servicesProvider));
    final copies = _kept.watch().listen((copy) {
      if (copy != null) state = CopyView(value: copy.value, isKnown: true);
    });
    final first = Timer(Duration.zero, refresh);
    ref
      ..onDispose(copies.cancel)
      ..onDispose(first.cancel)
      ..listen(isOnlineProvider, (_, isOnline) {
        if (isOnline) unawaited(refresh());
      });
    if (start.isKnown) return start;
    return switch (_kept.atHand) {
      final copy? => CopyView(value: copy.value, isKnown: true),
      null => start,
    };
  }

  Future<void> refresh() async {
    final result = await _kept.load();
    if (!ref.mounted) return;
    if (result case Err(:final failure)) {
      state = state.failed(failure);
    }
  }
}

typedef CopyProvider<T> = NotifierProvider<CopyNotifier<T>, CopyView<T>>;

/// Follows [of] while a screen shows it.
CopyProvider<T> copyProvider<T>(Kept<T> Function(Services services) of) =>
    NotifierProvider.autoDispose(() => CopyNotifier<T>(of, of));

/// The same, for one of many, such as a month.
CopyProvider<T> Function(A about) copyProviderFamily<T, A>(
  Kept<T> Function(Services services, A about) of,
) => NotifierProvider.autoDispose
    .family<CopyNotifier<T>, CopyView<T>, A>(
      (about) =>
          CopyNotifier<T>((services) => of(services, about), (of, about)),
    )
    .call;

/// What is in a copy, the dice until it is there, or why it can't be shown
/// with a way to try again.
class CopyArea<T> extends ConsumerWidget {
  const CopyArea(
    this.copy, {
    required this.icon,
    required this.builder,
    this.height = 184,
    super.key,
  });

  /// A [CopyNotifier]'s or a [LiveNotifier]'s.
  final NotifierProvider<Notifier<CopyView<T>>, CopyView<T>> copy;

  /// Of what it is about, when it can't be shown.
  final GameIconData icon;

  /// How much room the dice take.
  final double height;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(copy);
    if (view.isKnown) return builder(view.value as T);
    final failure = view.failure;
    if (failure == null) return LoadingArea(height: height);
    final words = AppLocalizations.of(context);
    return GameCard(
      child: StatePanel(
        icon: GameIcon(icon),
        message: words.problem(failure),
        isError: true,
        actionLabel: words.tryAgain,
        onAction: () => ref.invalidate(copy),
      ),
    );
  }
}
