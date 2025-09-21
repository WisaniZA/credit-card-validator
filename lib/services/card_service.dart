
import '../models/capture_card_model.dart';

class CardService {
  static const List<String> bannedCountries = [
    'North Korea',
    'Iran',
    'Syria',
    'Cuba'
  ];

  /// Detect card type (only Visa & Mastercard for South Africa)
  static String getCardType(String cardNumber) {
    String number = cardNumber.replaceAll(RegExp(r'\D'), '');

    if (number.isEmpty) return 'Unknown';

    // Visa: starts with 4
    if (number.startsWith('4')) return 'Visa';

    // MasterCard: starts with 51–55 OR 2221–2720
    if (number.startsWith(RegExp(r'5[1-5]'))) return 'Mastercard';
    if (number.length >= 4) {
      int prefix = int.tryParse(number.substring(0, 4)) ?? 0;
      if (prefix >= 2221 && prefix <= 2720) return 'Mastercard';
    }

    return 'Unknown';
  }

  /// Check if the country is banned
  static bool isCountryBanned(String country) {
    return bannedCountries
        .map((c) => c.toLowerCase())
        .contains(country.toLowerCase());
  }

  /// Prevent duplicate card numbers
  static bool isCardDuplicate(List<CapturedCardModel> cards, String cardNumber) {
    return cards.any((card) => card.cardNumber == cardNumber);
  }

  /// South African card number validation (Visa & MasterCard only)
  static bool isValidCardNumber(String cardNumber) {
    String number = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (number.length < 13 || number.length > 19) return false;

    String cardType = getCardType(number);
    if (cardType == 'Unknown') return false; // ❌ only allow Visa/MasterCard

    return _passesLuhn(number);
  }

  /// Luhn algorithm check
  static bool _passesLuhn(String number) {
    int sum = 0;
    bool alternate = false;

    for (int i = number.length - 1; i >= 0; i--) {
      int digit = int.parse(number[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return (sum % 10 == 0);
  }

  /// Validate CVV
  static bool isValidCVV(String cvv, String cardType) {
    if (cvv.isEmpty) return false;
    return cvv.length == 3; // SA cards use 3 digits
  }

  /// Validate expiry date (MM/YY format)
  static bool isValidExpiryDate(String expiryDate) {
    if (expiryDate.isEmpty || !expiryDate.contains('/')) return false;

    try {
      List<String> parts = expiryDate.split('/');
      if (parts.length != 2) return false;

      int month = int.parse(parts[0]);
      int year = int.parse(parts[1]);

      if (year < 100) year += 2000;

      if (month < 1 || month > 12) return false;

      DateTime now = DateTime.now();
      DateTime expiry = DateTime(year, month + 1, 0);

      return expiry.isAfter(now);
    } catch (e) {
      return false;
    }
  }
}
