/// Label of the member discount line, written the same way in the cart and
/// at checkout: "Ưu đãi hạng Bạc (3%)".
String memberDiscountLabel({String? tierLabel, double? percent}) {
  final tier = tierLabel?.trim() ?? '';
  if (tier.isEmpty) return 'Ưu đãi thành viên';
  if (percent == null || percent <= 0) return 'Ưu đãi hạng $tier';
  final rate = percent == percent.roundToDouble()
      ? percent.toStringAsFixed(0)
      : '$percent';
  return 'Ưu đãi hạng $tier ($rate%)';
}
