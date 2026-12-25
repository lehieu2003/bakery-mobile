import 'package:bakery_mobile/src/features/catalog/data/dtos/catalog_dto.dart';
import 'package:bakery_mobile/src/features/catalog/domain/made_to_order.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/category.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

// Same shape as GET /api/public/products/:slug: categories as
// { category: { id, slug, parentId, ... } }.
Product _product(List<Map<String, dynamic>> categories) => Product.fromJson({
  'id': 'p-1',
  'name': 'Bánh',
  'slug': 'banh',
  'price': 100000,
  'stock': 5,
  'categories': categories,
});

Map<String, dynamic> _cat(String id, String slug, {String? parentId}) => {
  'category': {'id': id, 'slug': slug, 'parentId': parentId},
};

// A slice of the live tree: two cake roots, one ingredient root with a child.
final _tree = [
  Category.fromJson(const {
    'id': 'c-birthday',
    'name': 'x',
    'slug': 'birthday-cakes',
  }),
  Category.fromJson(const {
    'id': 'c-tiramisu',
    'name': 'x',
    'slug': 'tiramisu',
  }),
  Category.fromJson(const {
    'id': 'c-dolambanh',
    'name': 'x',
    'slug': 'do-lam-banh',
    'children': [
      {
        'id': 'c-nguyenlieu',
        'name': 'x',
        'slug': 'nguyen-lieu-lam-banh',
        'children': [
          {'id': 'c-duong', 'name': 'x', 'slug': 'duong'},
        ],
      },
    ],
  }),
];

void main() {
  test('Product.fromJson reads the categories it belongs to', () {
    final product = _product([
      _cat('c-duong', 'duong', parentId: 'c-nguyenlieu'),
    ]);

    expect(product.categories.single.id, 'c-duong');
    expect(product.categories.single.slug, 'duong');
    expect(product.categories.single.parentId, 'c-nguyenlieu');
  });

  test('rootSlugByCategoryId maps every node to its root slug', () {
    final roots = rootSlugByCategoryId(_tree);

    expect(roots['c-birthday'], 'birthday-cakes');
    expect(roots['c-nguyenlieu'], 'do-lam-banh');
    expect(roots['c-duong'], 'do-lam-banh');
  });

  test('a product under a cake root is made to order', () {
    final product = _product([_cat('c-birthday', 'birthday-cakes')]);

    expect(isMadeToOrder(product), isTrue);
    expect(
      isMadeToOrder(product, rootSlugById: rootSlugByCategoryId(_tree)),
      isTrue,
    );
  });

  test('ingredients, tools and drinks are not made to order', () {
    final sugar = _product([
      _cat('c-duong', 'duong', parentId: 'c-nguyenlieu'),
    ]);
    final drink = _product([_cat('c-douong', 'do-uong')]);

    expect(
      isMadeToOrder(sugar, rootSlugById: rootSlugByCategoryId(_tree)),
      isFalse,
    );
    expect(isMadeToOrder(drink), isFalse);
  });

  test('a nested category without the tree is not treated as a cake', () {
    final sugar = _product([
      _cat('c-duong', 'duong', parentId: 'c-nguyenlieu'),
    ]);

    expect(isMadeToOrder(sugar), isFalse);
  });

  test(
    'list payloads leave parentId out: a nested slug is not taken for a root',
    () {
      // GET /api/public/products sends { category: { id, name, slug } } only.
      final sugar = _product([
        {
          'category': {'id': 'c-duong', 'name': 'Đường', 'slug': 'duong'},
        },
      ]);

      expect(isMadeToOrder(sugar), isFalse);
      expect(
        isMadeToOrder(sugar, rootSlugById: rootSlugByCategoryId(_tree)),
        isFalse,
      );
    },
  );

  test('the product detail DTO keeps the categories for the cake check', () {
    // Trimmed GET /api/public/products/:slug: the detail sends the whole
    // category row, parentId included.
    final product = ProductDto.fromJson(const {
      'id': 'p-1',
      'name': 'Bánh gato kem tươi',
      'slug': 'banh-gato-kem-tuoi',
      'price': '285000',
      'stock': 5,
      'categories': [
        {
          'productId': 'p-1',
          'categoryId': 'c-birthday',
          'category': {
            'id': 'c-birthday',
            'name': 'Bánh sinh nhật',
            'slug': 'birthday-cakes',
            'parentId': null,
            'level': 1,
          },
        },
      ],
    }).toDomain();

    expect(product.categories.single.slug, 'birthday-cakes');
    expect(isMadeToOrder(product), isTrue);
  });

  test('a product without categories is not made to order', () {
    expect(isMadeToOrder(_product(const [])), isFalse);
  });
}
