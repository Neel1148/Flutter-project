import 'package:flutter_application_1/data/product_data.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo orders only reference products in the catalog', () {
    final orders = CartStore.instance.orders;

    expect(orders, isNotEmpty);
    for (final order in orders) {
      for (final item in order.items) {
        expect(
          ProductData.products.any((product) => product.id == item.product.id),
          isTrue,
        );
      }
    }
  });
}
