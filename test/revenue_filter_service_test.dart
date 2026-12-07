import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:prodsys/models/address_model.dart';
import 'package:prodsys/models/order_item_model.dart';
import 'package:prodsys/models/order_model.dart';
import 'package:prodsys/services/revenue_filter_service.dart';

Order testOrder({required List<OrderItem> items, required double finalAmount}) {
  return Order(
    clientId: 'client',
    clientName: 'Cliente',
    items: items,
    creationDate: Timestamp.fromDate(DateTime(2026, 11, 15)),
    totalItemsAmount: items.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    ),
    finalAmount: finalAmount,
    paymentMethod: 'PIX',
    createdByUserId: 'user',
    createdByUserName: 'Usuário',
    deliveryAddress: Address(),
  );
}

OrderItem item(String productId, int quantity, double price) => OrderItem(
      productId: productId,
      sku: productId,
      productName: productId,
      quantity: quantity,
      finalUnitPrice: price,
      includesLid: false,
      logoType: 'Nenhum',
    );

void main() {
  const molds = {'t30': 'T-30', 't50': 'T-50'};

  test('excludes only the selected mold share of a mixed order', () {
    final order = testOrder(
      items: [item('t30', 2, 100), item('t50', 1, 300)],
      finalAmount:
          550, // R$ 50 in shipping/discount is allocated by item value.
    );

    expect(visibleRevenueForOrder(order, molds, {'T-30'}), 330);
    expect(visibleRevenueForOrder(order, molds, {'T-50'}), 220);
    expect(visibleRevenueForOrder(order, molds, {}), 550);
    expect(visibleRevenueForOrder(order, molds, {'T-30', 'T-50'}), 0);
  });

  test('keeps items whose product is no longer in the catalog', () {
    final order = testOrder(
      items: [item('t30', 1, 100), item('deleted', 1, 100)],
      finalAmount: 200,
    );

    expect(visibleRevenueForOrder(order, molds, {'T-30'}), 100);
  });

  test('uses quantities when an old order has no item prices', () {
    final order = testOrder(
      items: [item('t30', 1, 0), item('t50', 3, 0)],
      finalAmount: 80,
    );

    expect(visibleRevenueForOrder(order, molds, {'T-30'}), 60);
  });
}
