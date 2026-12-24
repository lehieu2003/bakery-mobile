import 'package:bakery_mobile/src/features/admin/shell/domain/admin_section.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every section has its own path under /admin', () {
    final paths = AdminSection.values.map((s) => s.path).toSet();
    expect(paths, hasLength(AdminSection.values.length));
    expect(paths.every((p) => p.startsWith('/admin/')), isTrue);
  });

  test('a location maps back to its section, screens below included', () {
    for (final section in AdminSection.values) {
      expect(AdminSectionPath.of(section.path), section);
    }
    expect(AdminSectionPath.of('/admin/orders/BK123'), AdminSection.orders);
    expect(
      AdminSectionPath.of('/admin/products/p-1/edit'),
      AdminSection.products,
    );
    expect(AdminSectionPath.of('/admin/products/new'), AdminSection.products);
  });

  test('a prefix that is not a whole segment does not match', () {
    expect(AdminSectionPath.of('/admin/ordersx'), AdminSection.dashboard);
    expect(AdminSectionPath.of('/admin'), AdminSection.dashboard);
  });
}
