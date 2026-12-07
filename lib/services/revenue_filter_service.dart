import '../models/order_model.dart';

/// Returns the share of a finalized order that remains after excluding molds.
/// Shipping and discounts follow the same proportion as the item subtotals.
double visibleRevenueForOrder(
  Order order,
  Map<String, String> moldByProductId,
  Set<String> excludedMolds,
) {
  if (excludedMolds.isEmpty || order.items.isEmpty) return order.finalAmount;

  final includedItems = order.items.where(
    (item) => !excludedMolds.contains(moldByProductId[item.productId]),
  );
  if (includedItems.length == order.items.length) return order.finalAmount;
  if (includedItems.isEmpty) return 0;

  final totalItems = order.items.fold<double>(
    0,
    (total, item) => total + item.totalPrice,
  );
  final includedTotal = includedItems.fold<double>(
    0,
    (total, item) => total + item.totalPrice,
  );

  // Old records can have no item prices. Use quantities so the filter still
  // behaves predictably for a mixed order with a zero subtotal.
  final totalWeight = totalItems > 0
      ? totalItems
      : order.items.fold<double>(0, (total, item) => total + item.quantity);
  final includedWeight = totalItems > 0
      ? includedTotal
      : includedItems.fold<double>(0, (total, item) => total + item.quantity);
  if (totalWeight <= 0) return order.finalAmount;

  return order.finalAmount * includedWeight / totalWeight;
}
