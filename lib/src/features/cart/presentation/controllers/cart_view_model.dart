import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';

import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/catalog/domain/made_to_order.dart';
import 'package:bakery_mobile/src/features/catalog/domain/models/product.dart';

class CartState {
  const CartState({this.items = const []});

  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);

  /// Some cake is baked to order: checkout offers a pickup day.
  bool get hasMadeToOrderItems => items.any((item) => item.madeToOrder);

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }
}

class CartViewModel extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  /// Adds one [product] (in [variant], if any). A cake baked to order may
  /// carry a [message] to write on it; the same cake with another message is
  /// another cake, so it gets its own line. [madeToOrder] defaults to what
  /// the product's categories say (see [isMadeToOrder]).
  void addProduct(
    Product product, {
    ProductVariant? variant,
    String? message,
    bool? madeToOrder,
  }) {
    final cake =
        madeToOrder ??
        isMadeToOrder(
          product,
          rootSlugById: ref.read(categoryRootSlugsProvider).valueOrNull,
        );
    final trimmed = message?.trim() ?? '';
    final cakeMessage = cake && trimmed.isNotEmpty ? trimmed : null;
    final next = [...state.items];
    final existingIndex = next.indexWhere(
      (item) =>
          item.productId == product.id &&
          item.variantId == variant?.id &&
          item.message == cakeMessage,
    );

    if (existingIndex >= 0) {
      final current = next[existingIndex];
      next[existingIndex] = current.copyWith(quantity: current.quantity + 1);
    } else {
      next.add(
        CartItem(
          productId: product.id,
          name: product.name,
          price: variant?.price ?? product.price,
          quantity: 1,
          imageUrl: product.thumbnail,
          variantId: variant?.id,
          variantName: variant?.name,
          message: cakeMessage,
          madeToOrder: cake,
        ),
      );
    }

    state = state.copyWith(items: next);
  }

  void increase(CartItem item) {
    _updateQty(item, item.quantity + 1);
  }

  void decrease(CartItem item) {
    final nextQty = item.quantity - 1;
    if (nextQty <= 0) {
      remove(item);
      return;
    }
    _updateQty(item, nextQty);
  }

  void remove(CartItem item) {
    final next = [...state.items]..remove(item);
    state = state.copyWith(items: next);
  }

  void clear() {
    state = const CartState();
  }

  void replaceItems(List<CartItem> items) {
    state = CartState(items: items);
  }

  void _updateQty(CartItem item, int qty) {
    final next = [...state.items];
    final index = next.indexOf(item);
    if (index < 0) return;
    next[index] = item.copyWith(quantity: qty);
    state = state.copyWith(items: next);
  }
}
