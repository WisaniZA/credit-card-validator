
import 'package:flutter/material.dart';
import 'models/capture_card_model.dart';
import 'services/storage_service.dart';
import 'widgets/card_form.dart';
import 'widgets/card_list.dart';
import 'widgets/scan_button.dart';

void main() {
  runApp(const CreditCardApp());
}

class CreditCardApp extends StatelessWidget {
  const CreditCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Credit Card Validator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const CreditCardHomePage(),
    );
  }
}

class CreditCardHomePage extends StatefulWidget {
  const CreditCardHomePage({super.key});

  @override
  _CreditCardHomePageState createState() => _CreditCardHomePageState();
}

class _CreditCardHomePageState extends State<CreditCardHomePage> {
  final List<CapturedCardModel> _capturedCards = [];
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadCapturedCards();
  }

  Future<void> _loadCapturedCards() async {
    final cards = await _storageService.loadCapturedCards();
    setState(() {
      _capturedCards
        ..clear()
        ..addAll(cards);
    });
  }

  Future<void> _saveCapturedCards() async {
    await _storageService.saveCapturedCards(_capturedCards);
  }

  void _handleCardSubmit(CapturedCardModel newCard) {
    setState(() {
      _capturedCards.add(newCard);
    });

    _saveCapturedCards();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Card captured successfully!')),
    );
  }

  void _handleScanCard(Function(String, String) onScanComplete) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ScanButton(
          onScanComplete: (String scannedNumber, String scannedType) {
            Navigator.pop(context);
            onScanComplete(scannedNumber, scannedType);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Card scanned: $scannedType ending in ${scannedNumber.substring(scannedNumber.length - 4)}',
                ),
              ),
            );
          },
          onScanPressed: () {
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Credit Card'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ✅ CardForm now gets scan handler with callback
              CardForm(
                onSubmit: _handleCardSubmit,
                onScanCard: (onScanComplete) => _handleScanCard(onScanComplete),
                existingCards: _capturedCards,
              ),
              const SizedBox(height: 32),
              CardList(cards: _capturedCards),
            ],
          ),
        ),
      ),
    );
  }
}
