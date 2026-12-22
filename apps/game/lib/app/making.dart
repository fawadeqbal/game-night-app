import 'package:gn_core/gn_core.dart';

/// A room or tournament that was made. What couldn't be set can still be set
/// in its lobby.
typedef Made = ({String code, Failure? price, Failure? public});

/// Makes something with a code of its own, then sets what it costs and that
/// anyone can join. Without [setPrice] it is free, and without [open] it is
/// only for those with the code.
Future<Result<Made>> make({
  required Future<Result<String>> Function() create,
  required Future<Result<String?>> Function(String code) idOf,
  required Future<Result<void>> Function(String id)? setPrice,
  required Future<Result<void>> Function(String id)? open,
}) async {
  final made = await create();
  if (made case Err(:final failure)) return Err(failure);
  final code = (made as Ok<String>).value;
  if (setPrice == null && open == null) {
    return Ok((code: code, price: null, public: null));
  }
  final found = await idOf(code);
  final id = found.valueOrNull;
  if (id == null) {
    final failure =
        found.failureOrNull ?? const UnexpectedFailure('not found once made');
    return Ok((
      code: code,
      price: setPrice == null ? null : failure,
      public: open == null ? null : failure,
    ));
  }
  // The price first, so nobody walks in before it is set.
  final priced = await setPrice?.call(id);
  final opened = await open?.call(id);
  return Ok((
    code: code,
    price: priced?.failureOrNull,
    public: opened?.failureOrNull,
  ));
}
