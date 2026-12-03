import 'package:hive/hive.dart';

String mesClave(DateTime fecha) =>
    '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}';

String dinero(int centavos) {
  final valor = centavos.abs();
  final signo = centavos < 0 ? '-' : '';
  return '$signo\$${valor ~/ 100}.${(valor % 100).toString().padLeft(2, '0')}';
}

int? leerMonto(String texto) {
  final valor = texto.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(valor)) return null;
  final partes = valor.split('.');
  final centavos = partes.length == 2 ? partes[1].padRight(2, '0') : '00';
  final total = int.parse(partes.first) * 100 + int.parse(centavos);
  return total > 0 ? total : null;
}

class Movimiento {
  const Movimiento(this.tipo, this.monto, this.descripcion, this.categoria, this.fecha);
  final String tipo, descripcion, categoria;
  final int monto;
  final DateTime fecha;

  factory Movimiento.desde(Map datos) => Movimiento(
        datos['tipo'] as String, datos['monto'] as int,
        datos['descripcion'] as String, datos['categoria'] as String,
        DateTime.parse(datos['fecha'] as String),
      );

  Map<String, Object> guardar() => {
        'tipo': tipo, 'monto': monto, 'descripcion': descripcion,
        'categoria': categoria, 'fecha': fecha.toIso8601String(),
      };
}

class Finanzas {
  Finanzas(this.movimientos, this.ajustes);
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
        mesClave(e.value.fecha) == mesClave(mes)).toList();
    lista.sort((a, b) {
      final fecha = b.value.fecha.compareTo(a.value.fecha);
      return fecha == 0 ? b.key.compareTo(a.key) : fecha;
    });
    return lista;
  }

  int presupuesto(DateTime mes) =>
      ajustes.get('presupuesto/${mesClave(mes)}', defaultValue: 0) as int;

  Future<void> fijarPresupuesto(DateTime mes, int monto) =>
      ajustes.put('presupuesto/${mesClave(mes)}', monto);

  Future<void> guardar(Movimiento movimiento, int? clave) async {
    if (clave == null) {
      await movimientos.add(movimiento.guardar());
    } else {
      await movimientos.put(clave, movimiento.guardar());
    }
  }
}
