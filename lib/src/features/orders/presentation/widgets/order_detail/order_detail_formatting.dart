import 'package:bakery_mobile/src/shared/utils/format_utils.dart';

String formatOrderMoney(double value) {
  return formatVnd(value);
}

String formatOrderDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} $hour:$minute';
}
