/// Decoding of the temperature reading carried in the report's status byte.
///
/// The tag encodes a TMP117 reading as TT = round((T + 40) × 2), with T
/// clamped to [−40, +85] °C, giving a 0.5 °C step:
/// - 0x00–0xFA: valid reading, T = TT / 2 − 40. 0x00 and 0xFA mean "at or
///   beyond" the lower and upper limit respectively.
/// - 0xFF: the sensor couldn't be read.
/// - 0xFB–0xFE: never sent, treated as invalid.
class StatusTemperature {
  static const int maxValidByte = 0xFA;

  /// Returns the temperature in °C encoded in [statusByte], or null if the
  /// byte is missing or does not hold a valid reading.
  static double? celsius(int? statusByte) {
    if (statusByte == null || statusByte < 0 || statusByte > maxValidByte) {
      return null;
    }
    return statusByte / 2 - 40;
  }

  /// Formats the temperature in [statusByte] for display, e.g. "22.5 °C",
  /// "≤ −40.0 °C" / "≥ 85.0 °C" at the range limits, or "invalid" if the
  /// byte does not hold a valid reading. Returns null if [statusByte] is null.
  static String? format(int? statusByte) {
    if (statusByte == null) {
      return null;
    }
    final value = celsius(statusByte);
    if (value == null) {
      return 'invalid';
    }
    final text = '${value.toStringAsFixed(1).replaceFirst('-', '−')} °C';
    if (statusByte == 0) {
      return '≤ $text';
    }
    if (statusByte == maxValidByte) {
      return '≥ $text';
    }
    return text;
  }

  /// Formats [statusByte] as a two-digit hex string, e.g. "0x7D".
  static String hex(int statusByte) =>
      '0x${statusByte.toRadixString(16).padLeft(2, '0').toUpperCase()}';
}
