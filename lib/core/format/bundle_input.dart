/// Accept decimal values typed with Arabic or Latin digits. Reject signs,
/// exponents, NaN, and amounts outside SQLite's integer range.
int? parseBundleBytes(String input, {bool gb = false}) {
  final normalized = normalizeDigits(input.trim()).replaceAll(RegExp('[٫,]'), '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(normalized)) return null;
  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite) return null;
  final scaled = value * (gb ? 1073741824 : 1048576);
  if (scaled >= 9223372036854775807) return null;
  return scaled.round();
}

String normalizeDigits(String text) =>
    text.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) => (m[0]!.codeUnitAt(0) & 15).toString());
