import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

void main() {
  test("a rule's code is made from the server's sentence", () {
    String code(String m) => RuleFailure.fromMessage(m).code;
    expect(code('It is not your turn'), 'it_is_not_your_turn');
    expect(code("You don't have enough"), 'you_dont_have_enough');
    expect(code('You need 1,500 more coins'), 'you_need_n_more_coins');
    expect(
      code('Room not found. Check the code.'),
      'room_not_found_check_the_code',
    );
  });
}
