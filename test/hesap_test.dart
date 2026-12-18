import 'package:flutter_test/flutter_test.dart';
import 'package:esa/main.dart';

void main() {
  test('Trifaze akım: U=380 V, √3=1,73, cosφ=0,80', () {
    expect(esaAgThreePhaseVoltage, 380);
    expect(esaThreePhaseCurrentFromKw(15, 380, 0.8), closeTo(28.5, 0.05));
    expect(esaThreePhaseCurrentFromKw(100, 380, 0.8), closeTo(190.1, 0.05));
    expect(esaThreePhaseCurrentFromKw(250, 380, 0.8), closeTo(475.4, 0.05));
  });

  test('kVA üzerinden akım: 400 kVA, 380 V', () {
    expect(esaThreePhaseCurrentFromKva(400, 380), closeTo(608.5, 0.05));
  });
}
