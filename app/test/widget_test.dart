
import 'package:flutter_test/flutter_test.dart';

import 'package:radar_imobiliario_pb/app.dart';

void main() {
  test('RadarApp deve ser instanciado corretamente', () {
    const app = RadarApp();

    expect(app, isA<RadarApp>());
  });
}