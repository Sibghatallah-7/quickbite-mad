import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'backend.dart';

/// Store settings the admin controls. Cart and checkout read these.
/// With Firebase they live in the `settings/store` document.
class StoreSettings extends ChangeNotifier {
  bool acceptingOrders = true;
  bool newOrderAlerts = true;
  int deliveryFee = 99;
  int minimumOrder = 300;
  String openingHours = '11:00 AM – 2:00 AM';
  String kitchenName = 'QuickBite Kitchen';
  String kitchenAddress = 'F-8 Markaz, Islamabad';

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  DocumentReference<Map<String, dynamic>> get _doc => Backend.db.collection('settings').doc('store');

  Map<String, dynamic> _toMap() => {
        'acceptingOrders': acceptingOrders,
        'newOrderAlerts': newOrderAlerts,
        'deliveryFee': deliveryFee,
        'minimumOrder': minimumOrder,
        'openingHours': openingHours,
        'kitchenName': kitchenName,
        'kitchenAddress': kitchenAddress,
      };

  /// Start listening once someone is signed in (isAdmin decides who may create the doc).
  void attach({required bool signedIn, required bool isAdmin}) {
    if (!Backend.enabled) return;
    _sub?.cancel();
    _sub = null;
    if (!signedIn) return;
    _sub = _doc.snapshots().listen((snap) {
      final m = snap.data();
      if (m == null) {
        if (isAdmin) _doc.set(_toMap());
        return;
      }
      acceptingOrders = (m['acceptingOrders'] ?? acceptingOrders) as bool;
      newOrderAlerts = (m['newOrderAlerts'] ?? newOrderAlerts) as bool;
      deliveryFee = (m['deliveryFee'] as num? ?? deliveryFee).toInt();
      minimumOrder = (m['minimumOrder'] as num? ?? minimumOrder).toInt();
      openingHours = (m['openingHours'] ?? openingHours) as String;
      kitchenName = (m['kitchenName'] ?? kitchenName) as String;
      kitchenAddress = (m['kitchenAddress'] ?? kitchenAddress) as String;
      notifyListeners();
    }, onError: (e) => debugPrint('settings listener: $e'));
  }

  void _changed() {
    notifyListeners();
    if (Backend.enabled) _doc.set(_toMap(), SetOptions(merge: true));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void setAcceptingOrders(bool v) {
    acceptingOrders = v;
    _changed();
  }

  void setNewOrderAlerts(bool v) {
    newOrderAlerts = v;
    _changed();
  }

  void setDeliveryFee(int v) {
    deliveryFee = v;
    _changed();
  }

  void setMinimumOrder(int v) {
    minimumOrder = v;
    _changed();
  }

  void setOpeningHours(String v) {
    openingHours = v;
    _changed();
  }
}
