import 'package:flutter/services.dart';

/// Checks for the card and mobile wallet forms on checkout.
/// Only the masked value (last 4 digits) ever leaves the device.
class PaymentValidation {
  static String digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  /// Luhn checksum used by all card networks.
  static bool luhn(String number) {
    final d = digits(number);
    if (d.length < 13 || d.length > 19) return false;
    var sum = 0;
    for (var i = 0; i < d.length; i++) {
      var n = int.parse(d[d.length - 1 - i]);
      if (i.isOdd) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
    }
    return sum % 10 == 0;
  }

  static String? cardNumber(String? v) {
    final d = digits(v ?? '');
    if (d.isEmpty) return 'Card number likhein';
    if (d.length < 13 || !luhn(d)) return 'Card number theek nahi hai';
    return null;
  }

  static String? cardName(String? v) =>
      (v ?? '').trim().length < 3 ? 'Card par likha naam likhein' : null;

  /// MM/YY, not in the past.
  static String? expiry(String? v, {DateTime? now}) {
    final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch((v ?? '').trim());
    if (m == null) return 'MM/YY likhein';
    final month = int.parse(m[1]!);
    final year = 2000 + int.parse(m[2]!);
    if (month < 1 || month > 12) return 'Month 01 se 12 ho';
    final n = now ?? DateTime.now();
    if (year < n.year || (year == n.year && month < n.month)) return 'Card expire ho chuka hai';
    return null;
  }

  static String? cvv(String? v) {
    final d = digits(v ?? '');
    return (d.length == 3 || d.length == 4) ? null : 'CVV 3 ya 4 digits';
  }

  /// Pakistani mobile number: 03XXXXXXXXX (11 digits).
  static String? walletNumber(String? v) {
    final d = digits(v ?? '');
    if (d.isEmpty) return 'Wallet ka mobile number likhein';
    return RegExp(r'^03\d{9}$').hasMatch(d) ? null : 'Number 03XXXXXXXXX jaisa ho (11 digits)';
  }

  static String last4(String s) {
    final d = digits(s);
    return d.length <= 4 ? d : d.substring(d.length - 4);
  }

  static String cardBrand(String number) {
    final d = digits(number);
    if (d.startsWith('4')) return 'Visa';
    if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(d)) return 'Mastercard';
    if (d.startsWith('62')) return 'UnionPay';
    return 'Card';
  }
}

/// "4111111111111111" -> "4111 1111 1111 1111" while typing.
class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = PaymentValidation.digits(newValue.text);
    final capped = d.length > 19 ? d.substring(0, 19) : d;
    final b = StringBuffer();
    for (var i = 0; i < capped.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(capped[i]);
    }
    final t = b.toString();
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

/// "1228" -> "12/28" while typing.
class ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var d = PaymentValidation.digits(newValue.text);
    if (d.length > 4) d = d.substring(0, 4);
    final t = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
