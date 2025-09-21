
class CapturedCardModel  {
  final String cardNumber;
  final String cardHolderName;
  final String expiryDate;
  final String cvvCode;
  final String country;
  final String cardType;

  CapturedCardModel ({
    required this.cardNumber,
    required this.cardHolderName,
    required this.expiryDate,
    required this.cvvCode,
    required this.country,
    required this.cardType,
  });

  // Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'cardNumber': cardNumber,
      'cardHolderName': cardHolderName,
      'expiryDate': expiryDate,
      'cvvCode': cvvCode,
      'country': country,
      'cardType': cardType,
    };
  }

  // Create from map
  static CapturedCardModel  fromMap(Map<String, dynamic> map) {
    return CapturedCardModel (
      cardNumber: map['cardNumber'],
      cardHolderName: map['cardHolderName'],
      expiryDate: map['expiryDate'],
      cvvCode: map['cvvCode'],
      country: map['country'],
      cardType: map['cardType'],
    );
  }

  // Convert to string for storage
  String toStringRepresentation() {
    return '$cardNumber|$cardHolderName|$expiryDate|$cvvCode|$country|$cardType';
  }

  // Create from string
  static CapturedCardModel  fromString(String representation) {
    final parts = representation.split('|');
    return CapturedCardModel (
      cardNumber: parts[0],
      cardHolderName: parts[1],
      expiryDate: parts[2],
      cvvCode: parts[3],
      country: parts[4],
      cardType: parts[5],
    );
  }
}