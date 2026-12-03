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

bool inMonth(DateTime fecha, DateTime mes) =>
    fecha.year == mes.year && fecha.month == mes.month;

int total(Iterable<Movimiento> filas, String tipo) =>
    filas.where((m) => m.tipo == tipo).fold<int>(0, (suma, m) => suma + m.monto);

Map<String, int> expensesByCategory(Iterable<Movimiento> filas) {
  final gastos = <String, int>{};
  for (final m in filas.where((m) => m.tipo == 'Gasto')) {
    gastos[m.categoria] = (gastos[m.categoria] ?? 0) + m.monto;
  }
  return gastos;
}

