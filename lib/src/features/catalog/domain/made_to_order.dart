import 'package:bakery_mobile/src/features/catalog/domain/models/category.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/product.dart';

/// Root categories of ingredients, tools and drinks: everything else is baked
/// to order. Same list as bakery-web's `deriveProductDetail`.
const Set<String> nonMadeToOrderRootSlugs = {
  'do-pha-che',
  'do-lam-banh',
  'do-uong',
  'ingredients',
};

/// Maps every category id in [roots] (at any depth) to the slug of its root.
Map<String, String> rootSlugByCategoryId(List<Category> roots) {
  final result = <String, String>{};
  void walk(Category node, String rootSlug) {
    result[node.id] = rootSlug;
    for (final child in node.children) {
      walk(child, rootSlug);
    }
  }

  for (final root in roots) {
    walk(root, root.slug);
  }
  return result;
}

/// Whether [product] is a cake baked to order, so it takes a message to write
/// on it and a pickup day. Decided by the root of its first category, like
/// the web. [rootSlugById] (from the category tree) answers for any category;
/// without it only a category the payload marks as a root answers on its own.
/// Anything else counts as not made to order: today every nested category
/// sits under an ingredient root.
bool isMadeToOrder(Product product, {Map<String, String>? rootSlugById}) {
  if (product.categories.isEmpty) return false;
  final first = product.categories.first;
  final rootSlug =
      rootSlugById?[first.id] ?? (first.isRoot == true ? first.slug : null);
  if (rootSlug == null) return false;
  return !nonMadeToOrderRootSlugs.contains(rootSlug);
}
