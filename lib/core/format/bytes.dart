class ByteFormatter {
  ByteFormatter._();

  static String format(int bytes, {String? locale, bool isArabic = false}) {
    if (bytes < 1024) {
      final unit = isArabic ? 'بايت' : 'B';
      return '$bytes $unit';
    } else if (bytes < 1024 * 1024) {
      final kb = bytes / 1024.0;
      final unit = isArabic ? 'كيلوبايت' : 'KB';
      return '${kb.toStringAsFixed(1)} $unit';
    } else if (bytes < 1024 * 1024 * 1024) {
      final mb = bytes / (1024.0 * 1024.0);
      final unit = isArabic ? 'ميجابايت' : 'MB';
      return '${mb.toStringAsFixed(1)} $unit';
    } else {
      final gb = bytes / (1024.0 * 1024.0 * 1024.0);
      final unit = isArabic ? 'جيجابايت' : 'GB';
      return '${gb.toStringAsFixed(2)} $unit';
    }
  }
}
