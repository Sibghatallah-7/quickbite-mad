import 'package:flutter_test/flutter_test.dart';
import 'package:quickbite/services/payment_validation.dart';

void main() {
  test('card number uses the Luhn check', () {
    expect(PaymentValidation.cardNumber('4111 1111 1111 1111'), isNull);
    expect(PaymentValidation.cardNumber('4111 1111 1111 1112'), isNotNull);
    expect(PaymentValidation.cardNumber(''), isNotNull);
    expect(PaymentValidation.cardBrand('5555555555554444'), 'Mastercard');
    expect(PaymentValidation.last4('4111 1111 1111 1111'), '1111');
  });

  test('expiry must be a real month and not in the past', () {
    final now = DateTime(2026, 12, 15);
    expect(PaymentValidation.expiry('12/26', now: now), isNull);
    expect(PaymentValidation.expiry('11/26', now: now), isNotNull);
    expect(PaymentValidation.expiry('13/28', now: now), isNotNull);
    expect(PaymentValidation.expiry('1228', now: now), isNotNull);
  });

  test('CVV and wallet number', () {
    expect(PaymentValidation.cvv('123'), isNull);
    expect(PaymentValidation.cvv('12'), isNotNull);
    expect(PaymentValidation.walletNumber('03001234567'), isNull);
    expect(PaymentValidation.walletNumber('0300123456'), isNotNull);
    expect(PaymentValidation.walletNumber('04001234567'), isNotNull);
  });
}
