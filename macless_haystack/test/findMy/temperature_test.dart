import 'package:macless_haystack/findMy/temperature.dart';
import 'package:test/test.dart';

void main() {
  test('decodes valid readings', () {
    expect(StatusTemperature.celsius(0x00), -40.0);
    expect(StatusTemperature.celsius(0x50), 0.0);
    expect(StatusTemperature.celsius(0x7D), 22.5);
    expect(StatusTemperature.celsius(0xFA), 85.0);
  });

  test('treats 0xFB-0xFF and null as invalid', () {
    for (final b in [0xFB, 0xFC, 0xFD, 0xFE, 0xFF]) {
      expect(StatusTemperature.celsius(b), isNull);
      expect(StatusTemperature.format(b), 'invalid');
    }
    expect(StatusTemperature.celsius(null), isNull);
    expect(StatusTemperature.format(null), isNull);
  });

  test('formats readings and range limits', () {
    expect(StatusTemperature.format(0x7D), '22.5 °C');
    expect(StatusTemperature.format(0x50), '0.0 °C');
    expect(StatusTemperature.format(0x4F), '−0.5 °C');
    expect(StatusTemperature.format(0x00), '≤ −40.0 °C');
    expect(StatusTemperature.format(0xFA), '≥ 85.0 °C');
    expect(StatusTemperature.hex(0x7D), '0x7D');
    expect(StatusTemperature.hex(0x05), '0x05');
  });
}
