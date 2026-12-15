import 'package:flutter/foundation.dart';
import '../models/models.dart';

const promoCode = 'QB200';
const promoDiscount = 200;

/// The customer's cart. Checkout reads the same totals shown in the cart.
class CartService extends ChangeNotifier {
  final List<CartItem> _items = [];
  bool _promoApplied = true;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get count => _items.fold(0, (s, i) => s + i.qty);
  int get subtotal => _items.fold(0, (s, i) => s + i.total);
  bool get promoApplied => _promoApplied && _items.isNotEmpty;

  int discount() => promoApplied ? (subtotal < promoDiscount ? subtotal : promoDiscount) : 0;

  int deliveryFee(int fee) => _items.isEmpty ? 0 : fee;

  int total(int fee) => subtotal + deliveryFee(fee) - discount();

  void add(FoodItem food, {bool large = false, List<Extra> extras = const [], int qty = 1}) {
    final item = CartItem(food: food, large: large, extras: List.of(extras), qty: qty);
    final existing = _items.where((i) => i.key == item.key);
    if (existing.isNotEmpty) {
      existing.first.qty += qty;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void increment(CartItem item) {
    item.qty++;
    notifyListeners();
  }

  void decrement(CartItem item) {
    item.qty--;
    if (item.qty <= 0) _items.remove(item);
    notifyListeners();
  }

  void applyPromo() {
    _promoApplied = true;
    notifyListeners();
  }

  void removePromo() {
    _promoApplied = false;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _promoApplied = true;
    notifyListeners();
  }
}
