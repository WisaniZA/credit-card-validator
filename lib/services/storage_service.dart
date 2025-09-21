
import 'package:shared_preferences/shared_preferences.dart';
import '../models/capture_card_model.dart';

class StorageService {
  static const String _cardsKey = 'capturedCards';

  Future<List<CapturedCardModel >> loadCapturedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final cards = prefs.getStringList(_cardsKey) ?? [];

    return cards.map((cardString) =>
        CapturedCardModel .fromString(cardString)).toList();
  }

  Future<void> saveCapturedCards(List<CapturedCardModel > cards) async {
    final prefs = await SharedPreferences.getInstance();
    final cardsList = cards.map((card) =>
        card.toStringRepresentation()).toList();
    await prefs.setStringList(_cardsKey, cardsList);
  }
}