import 'package:flutter/widgets.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What a widget shows from [from] on.
@immutable
final class WidgetMoment {
  const WidgetMoment(
    this.face, {
    required this.says,
    required this.location,
    this.from,
    this.facts,
    this.looks = '',
  });

  /// The same for every kind that has nothing of its own to tell.
  WidgetMoment.news({
    required String title,
    required String detail,
    required String? action,
    required this.location,
    this.from,
    this.facts,
    GameLook? look,
  }) : looks = '$look',
       says = [title, detail, ?action].join('. '),
       face = ((size, {required isRounded}) => NewsPhoneWidget(
         title: title,
         detail: detail,
         action: action,
         size: size,
         look: look,
         isRounded: isRounded,
       ));

  final Widget Function(PhoneWidgetSize size, {required bool isRounded}) face;

  /// Everything that is on it, in words.
  final String says;

  /// What shows but isn't in [says].
  final String looks;
  final String location;

  /// Null for at once.
  final DateTime? from;
  final WidgetFacts? facts;

  /// Another when anything on it is.
  String get sign => [
    from?.millisecondsSinceEpoch,
    says,
    looks,
    location,
    if (facts case final facts?) ...[facts.title, facts.detail, facts.share],
  ].join('|');

  bool _looksLike(WidgetMoment other) =>
      says == other.says && looks == other.looks && location == other.location;

  /// [all] without those that change nothing.
  static List<WidgetMoment> changes(Iterable<WidgetMoment> all) {
    final kept = <WidgetMoment>[];
    for (final moment in all) {
      if (kept.isEmpty || !moment._looksLike(kept.last)) kept.add(moment);
    }
    return kept;
  }
}
