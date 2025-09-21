
import 'package:flutter/material.dart';
import '../models/capture_card_model.dart';

class CardList extends StatelessWidget {
  final List<CapturedCardModel > cards;

  const CardList({Key? key, required this.cards}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Captured Cards',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        cards.isEmpty
            ? const Text('No cards captured yet.')
            : ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return Card(
              child: ListTile(
                title: Text('**** ${card.cardNumber.substring(card.cardNumber.length - 4)}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${card.cardType} - ${card.country}'),
                    Text('Exp: ${card.expiryDate}'),
                    Text('Holder: ${card.cardHolderName}'),
                  ],
                ),
                // trailing: Text('CVV: ${card.cvvCode}'),
                trailing: const Text('CVV: ***'),
              ),
            );
          },
        ),
      ],
    );
  }
}