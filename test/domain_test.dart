import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/finanzas.dart';

void main() {
  test('convierte dólares a centavos sin redondear', () {
    expect(leerMonto('12,35'), 1235);
    expect(leerMonto(' 0.01 '), 1);
    expect(leerMonto('12.3'), 1230);
    expect(dinero(-1235), r'-$12.35');
  });

  test('rechaza importes inválidos y separadores de miles', () {
    for (final texto in ['', '0', '-1', '1.234', '1,000.00']) {
      expect(leerMonto(texto), isNull, reason: texto);
    }
  });

  test('separa presupuestos de enero y diciembre por año', () {
    expect(mesClave(DateTime(2026, 1)), '2026-01');
    expect(mesClave(DateTime(2026, 0)), '2025-12');
  });
}
