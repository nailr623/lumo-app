import 'package:flutter/material.dart';

class TranslationProvider extends ChangeNotifier {
  bool _isEnabled = false;

  bool get isEnabled => _isEnabled;

  void toggleTranslation() {
    _isEnabled = !_isEnabled;
    notifyListeners();
  }

  String translate(String text, String targetLanguage) {
    // Placeholder for translation logic
    return text;
  }
}
