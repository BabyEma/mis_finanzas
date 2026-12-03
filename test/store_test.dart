import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mis_finanzas/domain.dart';
import 'package:mis_finanzas/store.dart';

void main() {
  test('conserva ajustes y movimientos al reabrir y permite editarlos', () async {
    final carpeta = await Directory.systemTemp.createTemp('mis_finanzas_test');
    Hive.init(carpeta.path);
    addTearDown(() async {
      await Hive.close();
      await carpeta.delete(recursive: true);
    });

    Future<FinanceStore> abrir() async => FinanceStore(
      await Hive.openBox<Map>('movimientos'),
      await Hive.openBox<dynamic>('ajustes'),
    );

    final mes = DateTime(2026, 12, 3);
    final enero = DateTime(2027, 1, 3);
    var datos = await abrir();
    await datos.agregarCategoria('Mascotas');
    await datos.fijarPresupuesto(mes, 60000);
    await datos.guardar(Movimiento('Gasto', 4975, 'Arena', 'Mascotas', mes), null);
    final clave = datos.delMes(mes).single.key;

    await Hive.close();
    datos = await abrir();
    expect(datos.categorias, contains('Mascotas'));
    expect(datos.presupuesto(mes), 60000);
    expect(datos.presupuesto(enero), 0);
    expect(datos.delMes(mes).single.value.monto, 4975);

    await datos.guardar(Movimiento('Gasto', 5000, 'Arena', 'Mascotas', enero), clave);
    expect(datos.delMes(mes), isEmpty);
    expect(datos.delMes(enero).single.value.monto, 5000);
    await datos.eliminar(clave);
    expect(datos.delMes(enero), isEmpty);
  });
}
