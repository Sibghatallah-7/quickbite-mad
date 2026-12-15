import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'backend.dart';
import 'cart_service.dart';

/// One list of orders shared by customers and admins.
/// A customer's order shows up in the admin's Orders tab right away, and
/// every status change the admin makes shows up on the customer's tracking screen.
///
/// With Firebase the list is a live copy of the `orders` collection: admins
/// see every order, customers see only their own.
class OrderService extends ChangeNotifier {
  final List<Order> _orders = [];
  int _nextNumber = 1048;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  OrderService() {
    if (!Backend.enabled) _seed();
  }

  CollectionReference<Map<String, dynamic>> get _col => Backend.db.collection('orders');

  /// Start listening for the signed-in user (null = signed out).
  void attach(AppUser? user) {
    if (!Backend.enabled) return;
    _sub?.cancel();
    _sub = null;
    _orders.clear();
    notifyListeners();
    if (user == null) return;
    final Query<Map<String, dynamic>> q =
        user.isAdmin ? _col : _col.where('customerEmail', isEqualTo: user.email);
    _sub = q.snapshots().listen((snap) {
      _orders
        ..clear()
        // Skip documents an older version of the app left behind.
        ..addAll(snap.docs
            .where((d) => d.data()['lines'] is List && d.data()['placedAt'] is num)
            .map((d) => Order.fromMap(d.id, d.data())));
      notifyListeners();
    }, onError: (e) => debugPrint('orders listener: $e'));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Next order number from a shared counter so ids never clash between phones.
  Future<String> _nextId() async {
    if (!Backend.enabled) return 'QB-${_nextNumber++}';
    final ref = Backend.db.collection('meta').doc('counters');
    final n = await Backend.db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final next = ((snap.data()?['nextOrder'] as num?) ?? 1001).toInt();
      tx.set(ref, {'nextOrder': next + 1}, SetOptions(merge: true));
      return next;
    });
    return 'QB-$n';
  }

  List<Order> get all {
    final list = List.of(_orders)..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    return list;
  }

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  List<Order> forCustomer(String email) => all.where((o) => o.customerEmail == email).toList();

  List<Order> withStatus(OrderStatus s) => all.where((o) => o.status == s).toList();

  /// Places ONE order from the cart and empties the cart. Returns the new order.
  Future<Order> placeOrder({
    required CartService cart,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String paymentMethod,
    required int deliveryFee,
  }) async {
    final order = Order(
      id: await _nextId(),
      customerName: name,
      customerEmail: email,
      customerPhone: phone,
      address: address,
      lines: cart.items
          .map((i) => OrderLine(
                foodId: i.food.id,
                name: i.food.name,
                image: i.food.image,
                options: i.optionsLabel,
                qty: i.qty,
                unitPrice: i.unitPrice,
              ))
          .toList(),
      deliveryFee: cart.deliveryFee(deliveryFee),
      discount: cart.discount(),
      paymentMethod: paymentMethod,
      placedAt: DateTime.now(),
    );
    // Firestore shows the write locally at once and syncs it in the background,
    // so the customer does not wait for the server round trip.
    if (Backend.enabled) {
      _col.doc(order.id).set(order.toMap()).catchError((Object e) => debugPrint('order save: $e'));
    }
    if (byId(order.id) == null) _orders.add(order);
    cart.clear();
    notifyListeners();
    return order;
  }

  void updateStatus(String id, OrderStatus status) {
    final o = byId(id);
    if (o == null || o.status == status) return;
    final at = DateTime.now();
    o.status = status;
    o.timeline[status] = at;
    notifyListeners();
    if (Backend.enabled) {
      _col.doc(id).update({
        'status': status.name,
        'timeline.${status.name}': at.millisecondsSinceEpoch,
      });
    }
  }

  // ---- Dashboard numbers (all computed from real orders) ----

  bool _isToday(DateTime t) {
    final n = DateTime.now();
    return t.year == n.year && t.month == n.month && t.day == n.day;
  }

  List<Order> get todays => _orders.where((o) => _isToday(o.placedAt)).toList();
  int get ordersToday => todays.length;
  int get revenueToday =>
      todays.where((o) => o.status != OrderStatus.cancelled).fold(0, (s, o) => s + o.total);
  int get pendingCount => _orders.where((o) => o.status == OrderStatus.pending).length;

  /// Revenue for the last 7 days, oldest first. Index 6 is today.
  List<int> get last7DaysRevenue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return _orders
          .where((o) =>
              o.status != OrderStatus.cancelled &&
              DateTime(o.placedAt.year, o.placedAt.month, o.placedAt.day) == day)
          .fold(0, (s, o) => s + o.total);
    });
  }

  /// Change vs. yesterday in percent, or null when there is nothing to compare.
  int? changeVsYesterday({required bool revenue}) {
    final now = DateTime.now();
    final y = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final yOrders = _orders.where((o) =>
        DateTime(o.placedAt.year, o.placedAt.month, o.placedAt.day) == y &&
        (!revenue || o.status != OrderStatus.cancelled));
    final before = revenue ? yOrders.fold(0, (s, o) => s + o.total) : yOrders.length;
    if (before == 0) return null;
    final nowVal = revenue ? revenueToday : ordersToday;
    return (((nowVal - before) / before) * 100).round();
  }

  // ---- Demo data ----

  void _seed() {
    final now = DateTime.now();
    DateTime ago({int days = 0, int minutes = 0}) =>
        now.subtract(Duration(days: days, minutes: minutes));

    OrderLine line(String id, String name, String img, int qty, int price, [String opt = 'Regular']) =>
        OrderLine(foodId: id, name: name, image: img, options: opt, qty: qty, unitPrice: price);

    const zinger = 'assets/images/zinger_burger.png';
    const pizza = 'assets/images/pepperoni_pizza.png';
    const biryani = 'assets/images/chicken_biryani.png';
    const fries = 'assets/images/loaded_fries.png';
    const sandwich = 'assets/images/club_sandwich.png';
    const drink = 'assets/images/cold_drink.png';

    Order make(String id, String name, String email, String phone, String addr, List<OrderLine> lines,
        DateTime at, OrderStatus status) {
      final tl = <OrderStatus, DateTime>{OrderStatus.pending: at};
      if (status == OrderStatus.cancelled) {
        tl[OrderStatus.cancelled] = at.add(const Duration(minutes: 3));
      } else {
        const flow = [OrderStatus.preparing, OrderStatus.onTheWay, OrderStatus.delivered];
        for (var i = 0; i < flow.length && flow[i].index <= status.index; i++) {
          tl[flow[i]] = at.add(Duration(minutes: 4 + i * 17));
        }
      }
      return Order(
        id: id,
        customerName: name,
        customerEmail: email,
        customerPhone: phone,
        address: addr,
        lines: lines,
        deliveryFee: 99,
        discount: 0,
        paymentMethod: 'Cash on Delivery',
        placedAt: at,
        status: status,
        timeline: tl,
      );
    }

    const ali = 'ali.khan@gmail.com';
    const aliAddr = 'Street 5, F-8/3, Islamabad';
    _orders.addAll([
      // Ali Khan's past orders
      make('QB-1031', 'Ali Khan', ali, '+92 300 1234567', aliAddr,
          [line('f3', 'Chicken Biryani', biryani, 2, 450)], ago(days: 3, minutes: 400), OrderStatus.delivered),
      make('QB-1022', 'Ali Khan', ali, '+92 300 1234567', aliAddr,
          [line('f2', 'Pepperoni Pizza', pizza, 1, 1299), line('f6', 'Chilled Soft Drink', drink, 2, 120, '345 ml')],
          ago(days: 6, minutes: 60), OrderStatus.delivered),
      make('QB-1015', 'Ali Khan', ali, '+92 300 1234567', aliAddr,
          [line('f4', 'Club Sandwich', sandwich, 1, 550)], ago(days: 13), OrderStatus.cancelled),
      // Other customers this week
      make('QB-1036', 'Bilal Ahmed', 'bilal@gmail.com', '+92 301 5550001', 'G-9/2, Islamabad',
          [line('f1', 'Zinger Burger', zinger, 3, 650), line('f5', 'Loaded Cheese Fries', fries, 2, 390)],
          ago(days: 5, minutes: 30), OrderStatus.delivered),
      make('QB-1038', 'Ayesha Noor', 'ayesha@gmail.com', '+92 302 5550002', 'E-11/3, Islamabad',
          [line('f2', 'Pepperoni Pizza', pizza, 2, 1299)], ago(days: 4, minutes: 90), OrderStatus.delivered),
      make('QB-1040', 'Hamza Ali', 'hamza@gmail.com', '+92 303 5550003', 'I-8/4, Islamabad',
          [line('f3', 'Chicken Biryani', biryani, 4, 450), line('f6', 'Chilled Soft Drink', drink, 4, 120, '345 ml')],
          ago(days: 2, minutes: 200), OrderStatus.delivered),
      make('QB-1042', 'Zara Shah', 'zara@gmail.com', '+92 304 5550004', 'F-10/1, Islamabad',
          [line('f1', 'Zinger Burger', zinger, 2, 650), line('f2', 'Pepperoni Pizza', pizza, 1, 1299)],
          ago(days: 1, minutes: 120), OrderStatus.delivered),
      make('QB-1043', 'Omar Farooq', 'omar@gmail.com', '+92 305 5550005', 'G-11/3, Islamabad',
          [line('f5', 'Loaded Cheese Fries', fries, 3, 390)], ago(days: 1, minutes: 30), OrderStatus.delivered),
      // Today
      make('QB-1044', 'Fatima Ahmed', 'fatima@gmail.com', '+92 321 9876543', 'Gulberg Greens, Islamabad',
          [line('f3', 'Chicken Biryani', biryani, 1, 450), line('f6', 'Chilled Soft Drink', drink, 1, 120, '345 ml')],
          ago(minutes: 95), OrderStatus.delivered),
      make('QB-1045', 'Hina Malik', 'hina@gmail.com', '+92 333 4567890', 'F-7/2, Islamabad',
          [line('f3', 'Chicken Biryani', biryani, 2, 450), line('f6', 'Chilled Soft Drink', drink, 2, 120, '345 ml')],
          ago(minutes: 9), OrderStatus.pending),
      make('QB-1046', 'Usman Tariq', 'usman@gmail.com', '+92 345 1112223', 'G-6/1, Islamabad',
          [line('f1', 'Zinger Burger', zinger, 1, 650)], ago(minutes: 6), OrderStatus.pending),
      make('QB-1047', 'Sara Ahmed', 'sara@gmail.com', '+92 312 3334445', 'F-11 Markaz, Islamabad',
          [line('f2', 'Pepperoni Pizza', pizza, 1, 1299), line('f5', 'Loaded Cheese Fries', fries, 1, 390)],
          ago(minutes: 14), OrderStatus.preparing),
    ]);
  }
}
