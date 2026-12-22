import 'package:bakery_mobile/src/features/membership/presentation/member_discount_label.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names the tier and its rate, the same in cart and checkout', () {
    expect(
      memberDiscountLabel(tierLabel: 'Bạc', percent: 3),
      'Ưu đãi hạng Bạc (3%)',
    );
  });

  test('keeps a fractional rate readable', () {
    expect(
      memberDiscountLabel(tierLabel: 'Vàng', percent: 7.5),
      'Ưu đãi hạng Vàng (7.5%)',
    );
  });

  test('falls back to a plain label while the tier is unknown', () {
    expect(memberDiscountLabel(), 'Ưu đãi thành viên');
    expect(memberDiscountLabel(tierLabel: '  '), 'Ưu đãi thành viên');
  });
}
