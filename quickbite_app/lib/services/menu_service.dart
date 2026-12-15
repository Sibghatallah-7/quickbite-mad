import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'backend.dart';

const foodImages = <String, String>{
  'Zinger Burger': 'assets/images/zinger_burger.png',
  'Pepperoni Pizza': 'assets/images/pepperoni_pizza.png',
  'Chicken Biryani': 'assets/images/chicken_biryani.png',
  'Loaded Fries': 'assets/images/loaded_fries.png',
  'Club Sandwich': 'assets/images/club_sandwich.png',
  'Cold Drink': 'assets/images/cold_drink.png',
  'Deal Banner': 'assets/images/deal_banner.png',
};

const menuCategories = ['Burgers', 'Pizza', 'Biryani', 'Sandwiches', 'Sides', 'Drinks', 'Deals'];
const dealId = 'deal_bitebox';

/// The single menu used by both the customer app and the admin panel.
///
/// With Firebase the menu lives in the `menu` collection. On a fresh project
/// the collection is empty: everyone sees the default menu below, and the
/// first admin to log in writes it to Firestore.
class MenuService extends ChangeNotifier {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  AppUser? _user;

  CollectionReference<Map<String, dynamic>> get _col => Backend.db.collection('menu');
  DocumentReference<Map<String, dynamic>>? get _userDoc =>
      _user == null ? null : Backend.db.collection('users').doc(_user!.id);

  /// Start listening for the signed-in user (null = signed out).
  Future<void> attach(AppUser? user) async {
    if (!Backend.enabled) return;
    _sub?.cancel();
    _sub = null;
    _user = user;
    if (user == null) return;
    try {
      final me = await _userDoc!.get();
      _favourites
        ..clear()
        ..addAll(List<String>.from(me.data()?['favourites'] as List? ?? const []));
      notifyListeners();
    } catch (e) {
      debugPrint('favourites: $e');
    }
    _sub = _col.snapshots().listen((snap) {
      // Only documents in this app's shape (older app versions may have left others).
      final docs = snap.docs.where((d) => d.data()['price'] is num && d.data()['sort'] is num).toList();
      if (docs.isEmpty) {
        if (user.isAdmin) _seedRemote();
        return; // keep showing the default menu
      }
      final items = docs.map((d) => MapEntry(d.data()['sort'] as num? ?? 0, FoodItem.fromMap(d.id, d.data())))
          .toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      _items
        ..clear()
        ..addAll(items.map((e) => e.value));
      notifyListeners();
    }, onError: (e) => debugPrint('menu listener: $e'));
  }

  bool _seeding = false;
  Future<void> _seedRemote() async {
    if (_seeding) return;
    _seeding = true;
    final batch = Backend.db.batch();
    for (var i = 0; i < _items.length; i++) {
      batch.set(_col.doc(_items[i].id), {..._items[i].toMap(), 'sort': i});
    }
    await batch.commit();
    _seeding = false;
  }

  void _save(FoodItem item, {int? sort}) {
    if (!Backend.enabled) return;
    _col.doc(item.id).set({...item.toMap(), 'sort': ?sort}, SetOptions(merge: true));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  final List<FoodItem> _items = [
    FoodItem(
      id: 'f1',
      name: 'Zinger Burger',
      shortDescription: 'Crispy fillet, mayo',
      description:
          'Crispy fried chicken fillet with fresh lettuce and our signature mayo in a toasted sesame bun.',
      category: 'Burgers',
      price: 650,
      image: 'assets/images/zinger_burger.png',
      rating: 4.8,
      ratingCount: '1.2k',
      prepTime: '15–20 min',
      kcal: 560,
    ),
    FoodItem(
      id: 'f2',
      name: 'Pepperoni Pizza',
      shortDescription: 'Medium · mozzarella, beef pepperoni',
      description: 'Medium pizza loaded with mozzarella cheese and spicy beef pepperoni slices.',
      category: 'Pizza',
      price: 1299,
      image: 'assets/images/pepperoni_pizza.png',
      rating: 4.7,
      ratingCount: '860',
      prepTime: '20–25 min',
      kcal: 1150,
    ),
    FoodItem(
      id: 'f3',
      name: 'Chicken Biryani',
      shortDescription: 'Sindhi style, raita',
      description: 'Spicy Sindhi style chicken biryani served with raita and salad.',
      category: 'Biryani',
      price: 450,
      image: 'assets/images/chicken_biryani.png',
      rating: 4.9,
      ratingCount: '2.1k',
      prepTime: '10–15 min',
      kcal: 720,
      hasExtras: false,
    ),
    FoodItem(
      id: 'f4',
      name: 'Club Sandwich',
      shortDescription: 'Grilled chicken, egg, fries on side',
      description: 'Triple decker with grilled chicken, egg, cheese and lettuce. Fries on the side.',
      category: 'Sandwiches',
      price: 550,
      image: 'assets/images/club_sandwich.png',
      available: false,
      rating: 4.5,
      ratingCount: '410',
      kcal: 640,
    ),
    FoodItem(
      id: 'f5',
      name: 'Loaded Cheese Fries',
      shortDescription: 'Cheddar sauce, jalapeños',
      description: 'Golden fries smothered in cheddar sauce and topped with jalapeños.',
      category: 'Sides',
      price: 390,
      image: 'assets/images/loaded_fries.png',
      rating: 4.6,
      ratingCount: '730',
      prepTime: '10 min',
      kcal: 480,
      hasExtras: false,
    ),
    FoodItem(
      id: 'f6',
      name: 'Chilled Soft Drink',
      shortDescription: '345 ml',
      description: 'Ice cold 345 ml soft drink.',
      category: 'Drinks',
      price: 120,
      image: 'assets/images/cold_drink.png',
      rating: 4.4,
      ratingCount: '300',
      prepTime: '2 min',
      kcal: 140,
      hasSizes: false,
      hasExtras: false,
    ),
    FoodItem(
      id: dealId,
      name: 'Bite Box Deal',
      shortDescription: 'Zinger + Fries + Drink',
      description: 'Zinger Burger, Loaded Cheese Fries and a Chilled Soft Drink. Save Rs 161.',
      category: 'Deals',
      price: 999,
      image: 'assets/images/deal_banner.png',
      rating: 4.8,
      ratingCount: '640',
      prepTime: '15–20 min',
      kcal: 1180,
      hasSizes: false,
      hasExtras: false,
    ),
  ];

  final Set<String> _favourites = Backend.enabled ? {} : {'f1', 'f3'};

  /// Everything, for the admin panel.
  List<FoodItem> get allItems => List.unmodifiable(_items);

  /// What customers can see and order.
  List<FoodItem> get availableItems => _items.where((i) => i.available).toList();

  /// Customer menu lists (the deal is shown as the banner instead).
  List<FoodItem> get customerMenu =>
      _items.where((i) => i.available && i.category != 'Deals').toList();

  int get unavailableCount => _items.where((i) => !i.available).length;

  FoodItem? byId(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  bool isFavourite(String id) => _favourites.contains(id);
  List<FoodItem> get favourites => _items.where((i) => _favourites.contains(i.id)).toList();
  void toggleFavourite(String id) {
    final adding = !_favourites.contains(id);
    adding ? _favourites.add(id) : _favourites.remove(id);
    notifyListeners();
    if (Backend.enabled) {
      _userDoc?.update({
        'favourites': adding ? FieldValue.arrayUnion([id]) : FieldValue.arrayRemove([id]),
      });
    }
  }

  void setAvailable(String id, bool value) {
    final item = byId(id);
    if (item == null) return;
    item.available = value;
    notifyListeners();
    _save(item);
  }

  void addItem({
    required String name,
    required String category,
    required int price,
    required String description,
    required String image,
    required bool available,
  }) {
    final item = FoodItem(
      id: 'f${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      shortDescription: description.length > 34 ? '${description.substring(0, 34)}…' : description,
      category: category,
      price: price,
      image: image,
      available: available,
      hasSizes: category != 'Drinks',
      hasExtras: category == 'Burgers' || category == 'Sandwiches' || category == 'Pizza',
    );
    _items.add(item);
    notifyListeners();
    _save(item, sort: DateTime.now().millisecondsSinceEpoch);
  }

  void updateItem(
    String id, {
    required String name,
    required String category,
    required int price,
    required String description,
    required String image,
    required bool available,
  }) {
    final i = byId(id);
    if (i == null) return;
    i
      ..name = name
      ..category = category
      ..price = price
      ..description = description
      ..shortDescription = description.length > 34 ? '${description.substring(0, 34)}…' : description
      ..image = image
      ..available = available;
    notifyListeners();
    _save(i);
  }

  void deleteItem(String id) {
    _items.removeWhere((i) => i.id == id);
    _favourites.remove(id);
    notifyListeners();
    if (Backend.enabled) _col.doc(id).delete();
  }
}
