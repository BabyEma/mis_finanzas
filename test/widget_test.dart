import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mis_finanzas/home.dart';
import 'package:mis_finanzas/store.dart';

void main() {
  late Directory carpeta;
  late FinanceStore datos;

  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('mis_finanzas_ui');
    Hive.init(carpeta.path);
    datos = FinanceStore(await Hive.openBox<Map>('movimientos'),
        await Hive.openBox<dynamic>('ajustes'));
  });

  tearDown(() async {
    await Hive.close();
    await carpeta.delete(recursive: true);
  });

  testWidgets('valida el monto y permite navegar sin escribir datos inválidos', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Inicio(datos: datos)));
    await tester.tap(find.byTooltip('Nuevo movimiento'));
    await tester.pumpAndSettle();
    final monto = find.byType(TextFormField).first;
    await tester.enterText(monto, '2.345');
    final guardar = find.text('Guardar movimiento');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(find.text('Escribe un monto positivo con hasta dos decimales.'), findsOneWidget);
    expect(datos.movimientos.isEmpty, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Presupuesto'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no has definido un presupuesto para este mes.'), findsOneWidget);
  });
}
