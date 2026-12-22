import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who a friend code belongs to. Null for a code nobody has.
final codeOwnerProvider = NotifierProvider.autoDispose
    .family<CodeOwner, CopyView<Person?>, String>(CodeOwner.new);

final class CodeOwner extends LiveNotifier<Person?> {
  CodeOwner(this.code);

  final String code;

  @override
  Object get about => (runtimeType, code);

  @override
  Future<Result<Person?>> ask() =>
      ref.read(servicesProvider).friends.byCode(code);
}
