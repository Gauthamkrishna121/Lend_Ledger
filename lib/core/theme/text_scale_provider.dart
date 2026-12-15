import 'package:flutter/material.dart';

/// Three accessibility font-size tiers for 40+ users.
enum AppTextSize {
  standard('Standard', 1.0),
  large('Large', 1.15),
  extraLarge('Extra Large', 1.30);

  const AppTextSize(this.label, this.scaleFactor);

  final String label;
  final double scaleFactor;
}

class TextScaleProvider extends ChangeNotifier {
  AppTextSize _textSize = AppTextSize.standard;

  AppTextSize get textSize => _textSize;
  double get scaleFactor => _textSize.scaleFactor;

  void setTextSize(AppTextSize size) {
    if (_textSize == size) return;
    _textSize = size;
    notifyListeners();
  }
}
