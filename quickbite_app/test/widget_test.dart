import 'package:flutter_test/flutter_test.dart';
import 'package:quickbite/models/models.dart';
import 'package:quickbite/services/auth_service.dart';
import 'package:quickbite/services/cart_service.dart';
import 'package:quickbite/services/menu_service.dart';
import 'package:quickbite/services/order_service.dart';
import 'package:quickbite/theme/app_theme.dart';

void main() {
  group('login role detection', () {
    test('admin account is detected as admin', () async {
      final auth = AuthService();
      expect(await auth.login('admin@quickbite.com', 'admin123'), isNull);
      expect(auth.isAdmin, isTrue);
    });

    test('admin with wrong password fails', () async {
      final auth = AuthService();
      expect(await auth.login('admin@quickbite.com', 'nope'), isNotNull);
      expect(auth.currentUser, isNull);
    });

    test('normal account is a customer', () async {
      final auth = AuthService();
      expect(await auth.login('ali.khan@gmail.com', 'ali12345'), isNull);
      expect(auth.isAdmin, isFalse);
    });
  });

  group('cart and checkout', () {
    test('checkout total matches cart total and creates exactly one order', () async {
      final menu = MenuService();
      final cart = CartService();
      final orders = OrderService();
      final before = orders.all.length;

      final zinger = menu.byId('f1')!;
      cart.add(zinger, extras: [availableExtras.first], qty: 2); // (650+80)*2 = 1460
      cart.add(menu.byId('f5')!); // 390
      expect(cart.subtotal, 1850);
      final expectedTotal = cart.total(99); // 1850 + 99 - 200
      expect(expectedTotal, 1749);

      final order = await orders.placeOrder(
        cart: cart,
        name: 'Ali Khan',
        email: 'ali.khan@gmail.com',
        phone: '+92 300 1234567',
        address: 'Street 5, F-8/3, Islamabad',
        paymentMethod: 'Cash on Delivery',
        deliveryFee: 99,
      );

      expect(order.total, expectedTotal);
      expect(order.lines, hasLength(2));
      expect(orders.all.length, before + 1);
      expect(cart.isEmpty, isTrue);
      expect(order.status, OrderStatus.pending);
    });

    test('admin status change is what the customer sees', () async {
      final menu = MenuService();
      final cart = CartService()..add(menu.byId('f3')!);
      final orders = OrderService();
      final order = await orders.placeOrder(
        cart: cart,
        name: 'Ali Khan',
        email: 'ali.khan@gmail.com',
        phone: '1',
        address: 'x',
        paymentMethod: 'Cash on Delivery',
        deliveryFee: 99,
      );
      orders.updateStatus(order.id, OrderStatus.preparing);
      orders.updateStatus(order.id, OrderStatus.onTheWay);
      final seenByCustomer = orders.forCustomer('ali.khan@gmail.com').firstWhere((o) => o.id == order.id);
      expect(seenByCustomer.status, OrderStatus.onTheWay);
      expect(seenByCustomer.timeline.keys, containsAll([OrderStatus.pending, OrderStatus.preparing, OrderStatus.onTheWay]));
    });

    test('unavailable items are hidden from customers', () {
      final menu = MenuService();
      menu.setAvailable('f1', false);
      expect(menu.customerMenu.any((i) => i.id == 'f1'), isFalse);
      expect(menu.allItems.any((i) => i.id == 'f1'), isTrue);
    });
  });

  test('Rs formatting uses Pakistani grouping', () {
    expect(formatRs(650), 'Rs 650');
    expect(formatRs(62400), 'Rs 62,400');
    expect(formatRs(384600), 'Rs 3,84,600');
  });

  test('order survives the Firestore round trip', () async {
    final menu = MenuService();
    final cart = CartService()..add(menu.byId('f1')!, qty: 2);
    final orders = OrderService();
    final o = await orders.placeOrder(
      cart: cart,
      name: 'Ali Khan',
      email: 'ali.khan@gmail.com',
      phone: '1',
      address: 'x',
      paymentMethod: 'Cash on Delivery',
      deliveryFee: 99,
    );
    orders.updateStatus(o.id, OrderStatus.preparing);
    final back = Order.fromMap(o.id, o.toMap());
    expect(back.total, o.total);
    expect(back.status, OrderStatus.preparing);
    expect(back.timeline.keys, containsAll([OrderStatus.pending, OrderStatus.preparing]));
    expect(back.lines.single.qty, 2);
    final food = menu.byId('f2')!;
    expect(FoodItem.fromMap(food.id, food.toMap()).price, food.price);
  });
}
