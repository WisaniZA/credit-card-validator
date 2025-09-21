
import 'package:flutter/material.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import '../models/capture_card_model.dart';
import '../services/card_service.dart';

class CardForm extends StatefulWidget {
  final void Function(CapturedCardModel) onSubmit;
  final void Function(Function(String, String) onScanComplete) onScanCard;
  final List<CapturedCardModel> existingCards;

  const CardForm({
    Key? key,
    required this.onSubmit,
    required this.onScanCard,
    required this.existingCards,
  }) : super(key: key);

  @override
  _CardFormState createState() => _CardFormState();
}

class _CardFormState extends State<CardForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Form fields
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  String country = '';
  String cardType = 'Unknown';

  bool isCvvFocused = false;

  void _updateCardType() {
    setState(() {
      cardType = CardService.getCardType(cardNumber);
    });
  }

  void _submitForm() {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      if (CardService.isCountryBanned(country)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cards from $country are not accepted.')),
        );
        return;
      }

      if (CardService.isCardDuplicate(
          widget.existingCards, cardNumber.replaceAll(' ', ''))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This card has already been captured.')),
        );
        return;
      }

      final newCard = CapturedCardModel(
        cardNumber: cardNumber.replaceAll(' ', ''),
        cardHolderName: cardHolderName,
        expiryDate: expiryDate,
        cvvCode: cvvCode,
        country: country,
        cardType: cardType,
      );

      widget.onSubmit(newCard);

      formKey.currentState!.reset();
      setState(() {
        cardNumber = '';
        expiryDate = '';
        cardHolderName = '';
        cvvCode = '';
        country = '';
        cardType = 'Unknown';
        isCvvFocused = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CreditCardWidget(
          cardNumber: cardNumber,
          expiryDate: expiryDate,
          cardHolderName: cardHolderName,
          cvvCode: cvvCode,
          showBackView: isCvvFocused,
          obscureCardNumber: true,
          obscureCardCvv: true,
          isHolderNameVisible: true,
          cardBgColor: Colors.black87,
          isSwipeGestureEnabled: false,
          onCreditCardWidgetChange: (_) {},
        ),
        const SizedBox(height: 16),
        Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Card Number',
                  hintText: 'XXXX XXXX XXXX XXXX',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    cardNumber = value;
                  });
                  _updateCardType();
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a card number';
                  }
                  if (!CardService.isValidCardNumber(value)) {
                    return 'Please enter a valid South African Visa or MasterCard number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Expiry Date',
                  hintText: 'MM/YY',
                ),
                keyboardType: TextInputType.datetime,
                onChanged: (value) {
                  setState(() {
                    expiryDate = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter expiry date';
                  }
                  if (!CardService.isValidExpiryDate(value)) {
                    return 'Please enter a valid expiry date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Focus(
                onFocusChange: (hasFocus) {
                  setState(() {
                    isCvvFocused = hasFocus;
                  });
                },
                child: TextFormField(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'CVV',
                    hintText: 'XXX',
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: !isCvvFocused,
                  // obscureText: false,
                  onChanged: (value) {
                    setState(() {
                      cvvCode = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter CVV';
                    }
                    if (!CardService.isValidCVV(value, cardType)) {
                      return 'Please enter a valid CVV';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Card Holder',
                  hintText: 'John',
                ),
                onChanged: (value) {
                  setState(() {
                    cardHolderName = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter card holder name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Issuing Country',
                  hintText: 'South Africa',
                ),
                onChanged: (value) {
                  setState(() {
                    country = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the issuing country';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Card Type: $cardType',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text('Validate'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      widget.onScanCard((String scannedNumber, String scannedType) {
                        setState(() {
                          cardNumber = scannedNumber;
                          cardType = scannedType;
                        });
                      });
                    },
                    child: const Text('Scan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
