/// All data models for QuickBite. Customer and admin screens share these,
/// so a change on one side (menu, order status) shows up on the other.
library;

enum UserRole { customer, admin }

class AppUser {
  final String id;
  String name;
  final String email;
  String phone;
  String address;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.role = UserRole.customer,
  });

  bool get isAdmin => role == UserRole.admin;

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'role': role.name,
      };

  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
        id: id,
        name: (m['name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        role: m['role'] == 'admin' ? UserRole.admin : UserRole.customer,
      );

  String get firstName => name.trim().split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class FoodItem {
  final String id;
  String name;
  String description;
  String shortDescription;
  String category;
  int price; // Rs
  String image; // asset path
  bool available;
  double rating;
  String ratingCount;
  String prepTime;
  int kcal;
  bool hasSizes;
  bool hasExtras;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.category,
    required this.price,
    required this.image,
    this.available = true,
    this.rating = 4.5,
    this.ratingCount = '120',
    this.prepTime = '15–20 min',
    this.kcal = 400,
    this.hasSizes = true,
    this.hasExtras = true,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'shortDescription': shortDescription,
        'category': category,
        'price': price,
        'image': image,
        'available': available,
        'rating': rating,
        'ratingCount': ratingCount,
        'prepTime': prepTime,
        'kcal': kcal,
        'hasSizes': hasSizes,
        'hasExtras': hasExtras,
      };

  factory FoodItem.fromMap(String id, Map<String, dynamic> m) => FoodItem(
        id: id,
        name: (m['name'] ?? '') as String,
        description: (m['description'] ?? '') as String,
        shortDescription: (m['shortDescription'] ?? '') as String,
        category: (m['category'] ?? 'Burgers') as String,
        price: (m['price'] as num? ?? 0).toInt(),
        image: (m['image'] ?? 'assets/images/zinger_burger.png') as String,
        available: (m['available'] ?? true) as bool,
        rating: (m['rating'] as num? ?? 4.5).toDouble(),
        ratingCount: (m['ratingCount'] ?? '0') as String,
        prepTime: (m['prepTime'] ?? '15–20 min') as String,
        kcal: (m['kcal'] as num? ?? 0).toInt(),
        hasSizes: (m['hasSizes'] ?? true) as bool,
        hasExtras: (m['hasExtras'] ?? true) as bool,
      );
}

class Extra {
  final String name;
  final int price;
  const Extra(this.name, this.price);
}

const largeSizeExtraPrice = 150;
const availableExtras = [Extra('Extra Cheese Slice', 80), Extra('Jalapeños', 50)];

class CartItem {
  final FoodItem food;
  final bool large;
  final List<Extra> extras;
  int qty;

  CartItem({required this.food, this.large = false, this.extras = const [], this.qty = 1});

  /// Same food with the same options stacks into one line.
  String get key => '${food.id}|$large|${extras.map((e) => e.name).join(',')}';

  int get unitPrice =>
      food.price + (large ? largeSizeExtraPrice : 0) + extras.fold(0, (s, e) => s + e.price);

  int get total => unitPrice * qty;

  String get optionsLabel {
    final parts = <String>[if (food.hasSizes) (large ? 'Large' : 'Regular'), ...extras.map((e) => e.name)];
    return parts.join(' · ');
  }
}

enum OrderStatus { pending, preparing, onTheWay, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => 'Pending',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.onTheWay => 'On the way',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };

  bool get isActive =>
      this == OrderStatus.pending || this == OrderStatus.preparing || this == OrderStatus.onTheWay;
}

class OrderLine {
  final String foodId;
  final String name;
  final String image;
  final String options;
  final int qty;
  final int unitPrice;

  const OrderLine({
    required this.foodId,
    required this.name,
    required this.image,
    required this.options,
    required this.qty,
    required this.unitPrice,
  });

  int get total => qty * unitPrice;

  Map<String, dynamic> toMap() => {
        'foodId': foodId,
        'name': name,
        'image': image,
        'options': options,
        'qty': qty,
        'unitPrice': unitPrice,
      };

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
        foodId: (m['foodId'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        image: (m['image'] ?? '') as String,
        options: (m['options'] ?? '') as String,
        qty: (m['qty'] as num? ?? 1).toInt(),
        unitPrice: (m['unitPrice'] as num? ?? 0).toInt(),
      );
}

class Order {
  final String id; // e.g. QB-1048
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String address;
  final List<OrderLine> lines;
  final int deliveryFee;
  final int discount;
  final String paymentMethod;
  final DateTime placedAt;
  OrderStatus status;

  /// When each step happened. Tracking screen and admin read the same map.
  final Map<OrderStatus, DateTime> timeline;

  Order({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.address,
    required this.lines,
    required this.deliveryFee,
    required this.discount,
    required this.paymentMethod,
    required this.placedAt,
    this.status = OrderStatus.pending,
    Map<OrderStatus, DateTime>? timeline,
  }) : timeline = timeline ?? {OrderStatus.pending: placedAt};

  int get subtotal => lines.fold(0, (s, l) => s + l.total);
  int get total => subtotal + deliveryFee - discount;
  int get itemCount => lines.fold(0, (s, l) => s + l.qty);

  String get itemsSummary =>
      lines.map((l) => l.qty > 1 ? '${l.name} ×${l.qty}' : l.name).join(', ');

  /// Firestore shape. Dates are stored as milliseconds so the model has no
  /// Firebase dependency (and the in-memory mode and tests stay simple).
  Map<String, dynamic> toMap() => {
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerPhone': customerPhone,
        'address': address,
        'lines': lines.map((l) => l.toMap()).toList(),
        'deliveryFee': deliveryFee,
        'discount': discount,
        'paymentMethod': paymentMethod,
        'placedAt': placedAt.millisecondsSinceEpoch,
        'status': status.name,
        'timeline': timeline.map((k, v) => MapEntry(k.name, v.millisecondsSinceEpoch)),
        'total': total,
      };

  factory Order.fromMap(String id, Map<String, dynamic> m) {
    OrderStatus parse(Object? v) =>
        OrderStatus.values.firstWhere((s) => s.name == v, orElse: () => OrderStatus.pending);
    DateTime time(Object? v) => DateTime.fromMillisecondsSinceEpoch((v as num? ?? 0).toInt());
    final tl = <OrderStatus, DateTime>{};
    (m['timeline'] as Map? ?? {}).forEach((k, v) => tl[parse(k)] = time(v));
    return Order(
      id: id,
      customerName: (m['customerName'] ?? '') as String,
      customerEmail: (m['customerEmail'] ?? '') as String,
      customerPhone: (m['customerPhone'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      lines: (m['lines'] as List? ?? [])
          .map((l) => OrderLine.fromMap(Map<String, dynamic>.from(l as Map)))
          .toList(),
      deliveryFee: (m['deliveryFee'] as num? ?? 0).toInt(),
      discount: (m['discount'] as num? ?? 0).toInt(),
      paymentMethod: (m['paymentMethod'] ?? '') as String,
      placedAt: time(m['placedAt']),
      status: parse(m['status']),
      timeline: tl.isEmpty ? null : tl,
    );
  }
}
