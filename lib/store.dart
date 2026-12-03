import 'package:hive/hive.dart';
import 'domain.dart';

class FinanceStore {
  FinanceStore(this.movimientos, this.ajustes);
  final Box<Map> movimientos;
  final Box<dynamic> ajustes;

  List<String> get categorias => List<String>.from(
        ajustes.get('categorias', defaultValue: ['Comida', 'Transporte', 'Salario', 'Otros']) as List,
      );

  Future<void> agregarCategoria(String nombre) async {
    final lista = categorias;
    final valor = nombre.trim();
    if (valor.isEmpty || valor.toLowerCase() == 'todas' || lista.any((c) => c.toLowerCase() == valor.toLowerCase())) {
      throw const FormatException('Escribe una categoría nueva.');
    }
    await ajustes.put('categorias', [...lista, valor]);
  }

  List<MapEntry<int, Movimiento>> delMes(DateTime mes) {
    final lista = movimientos.toMap().entries.map((e) =>
        MapEntry(e.key as int, Movimiento.desde(e.value))).where((e) =>
        inMonth(e.value.fecha, mes)).toList();
    lista.sort((a, b) {
      final fecha = b.value.fecha.compareTo(a.value.fecha);
      return fecha == 0 ? b.key.compareTo(a.key) : fecha;
    });
    return lista;
  }

  int presupuesto(DateTime mes) =>
      ajustes.get('presupuesto/${mesClave(mes)}', defaultValue: 0) as int;

  Future<void> fijarPresupuesto(DateTime mes, int monto) async {
    if (monto <= 0 || monto > 99999999999) throw const FormatException('Presupuesto inválido.');
    await ajustes.put('presupuesto/${mesClave(mes)}', monto);
  }

  Future<void> eliminar(int clave) => movimientos.delete(clave);

  Future<void> guardar(Movimiento movimiento, int? clave) async {
    if (!['Ingreso', 'Gasto'].contains(movimiento.tipo) ||
        movimiento.monto <= 0 || movimiento.monto > 99999999999 ||
        !categorias.contains(movimiento.categoria)) {
      throw const FormatException('Revisa el tipo, el monto y la categoría.');
    }
    if (clave != null && !movimientos.containsKey(clave)) {
      throw StateError('El movimiento ya no existe.');
    }
    if (clave == null) {
      await movimientos.add(movimiento.guardar());
    } else {
      await movimientos.put(clave, movimiento.guardar());
    }
  }
}
