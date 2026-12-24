import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.imageUrl,
    this.variantId,
    this.variantName,
    this.message,
    this.madeToOrder = false,
  });

  /// A line of a past order put back in the cart. The server tells cakes
  /// (`type: 'cake'`) from ingredients; the message is not carried over.
  factory CartItem.fromReorder(ReorderPreparedItem item) {
    final variantName = item.variantName;
    return CartItem(
      productId: item.productId,
      variantId: item.variantId,
      variantName: variantName,
      name: variantName == null || variantName.isEmpty
          ? item.name
          : '${item.name} ($variantName)',
      price: item.price,
      quantity: item.quantity,
      imageUrl: item.image,
      madeToOrder: item.type == 'cake',
    );
  }

  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String? imageUrl;
  final String? variantId;
  final String? variantName;

  /// Text to write on the cake (trimmed, never empty); null for none.
  final String? message;

  /// A cake baked to order: the order then asks for a pickup day.
  final bool madeToOrder;

  double get lineTotal => price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl,
      variantId: variantId,
      variantName: variantName,
      message: message,
      madeToOrder: madeToOrder,
    );
  }

  /// One `items[]` entry of POST /api/orders. The server prices the line from
  /// [variantId] (falling back to the product price without it) and stores
  /// [message] on the order item.
  Map<String, dynamic> toOrderItemPayload() {
    return {
      'productId': productId,
      if (variantId != null && variantId!.isNotEmpty) 'variantId': variantId,
      'name': name,
      'price': price,
      'quantity': quantity,
      if (message != null) 'message': message,
    };
  }
}
