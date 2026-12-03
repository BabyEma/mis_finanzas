import 'package:flutter_test/flutter_test.dart';
import 'package:mis_finanzas/domain.dart';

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
  test('calcula balance y agrupa solo los gastos del mes y año elegidos', () {
    final mes = DateTime(2026, 12);
    final movimientos = [
      Movimiento('Ingreso', 100000, '', 'Salario', mes),
      Movimiento('Gasto', 15025, '', 'Comida', mes),
      Movimiento('Gasto', 4975, '', 'Mascotas', mes),
      Movimiento('Gasto', 900, '', 'Comida', DateTime(2025, 12)),
    ].where((m) => inMonth(m.fecha, mes));
    expect(total(movimientos, 'Ingreso') - total(movimientos, 'Gasto'), 80000);
    expect(expensesByCategory(movimientos), {'Comida': 15025, 'Mascotas': 4975});
  });
}
