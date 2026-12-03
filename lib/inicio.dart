import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'finanzas.dart';
import 'formulario.dart';

const meses = ['enero','febrero','marzo','abril','mayo','junio','julio',
  'agosto','septiembre','octubre','noviembre','diciembre'];

class Inicio extends StatefulWidget {
  const Inicio({super.key, required this.datos});
  final Finanzas datos;
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  DateTime mes = DateTime.now();
  int pagina = 0;
  String busqueda = '', categoria = '', tipo = '';
  late final cambios = Listenable.merge([
    widget.datos.movimientos.listenable(), widget.datos.ajustes.listenable(),
  ]);

  Future<void> editar([MapEntry<int, Movimiento>? fila]) async {
    final hoy = DateTime.now();
    final fecha = mesClave(hoy) == mesClave(mes) ? hoy : DateTime(mes.year, mes.month);
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) =>
      Formulario(datos: widget.datos, fecha: fecha, anterior: fila)));
  }

  Future<void> eliminar(MapEntry<int, Movimiento> fila) async {
    final confirmar = await showDialog<bool>(context: context, builder: (ctx) =>
      AlertDialog(title: const Text('¿Eliminar movimiento?'), content: Text(fila.value.descripcion),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ]));
    if (confirmar == true) await widget.datos.movimientos.delete(fila.key);
  }

  Future<void> ingresarValor({required bool esPresupuesto}) async {
    final formulario = GlobalKey<FormState>();
    String valor = '';
    final nuevo = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(esPresupuesto ? 'Presupuesto del mes' : 'Nueva categoría'),
      content: Form(key: formulario, child: TextFormField(autofocus: true,
        decoration: InputDecoration(labelText: esPresupuesto ? 'Límite en dólares' : 'Nombre'),
        keyboardType: esPresupuesto ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        onChanged: (v) => valor = v.trim(),
        validator: (_) {
          if (esPresupuesto) return leerMonto(valor) == null ? 'Escribe un monto positivo.' : null;
          if (valor.isEmpty) return 'Escribe un nombre.';
          if (valor.toLowerCase() == 'todas') return 'Todas se reserva para el filtro.';
          return widget.datos.categorias.any((c) => c.toLowerCase() == valor.toLowerCase())
              ? 'Ya existe esa categoría.' : null;
        })),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () {
          if (formulario.currentState!.validate()) Navigator.pop(ctx, valor);
        }, child: const Text('Guardar')),
      ]));
    if (nuevo == null) return;
    if (esPresupuesto) {
      await widget.datos.fijarPresupuesto(mes, leerMonto(nuevo)!);
    } else {
      await widget.datos.agregarCategoria(nuevo);
    }
  }

  int total(List<MapEntry<int, Movimiento>> filas, String clase) =>
      filas.where((e) => e.value.tipo == clase).fold<int>(0, (s, e) => s + e.value.monto);

  Widget cifra(String titulo, int valor) =>
      ListTile(title: Text(titulo), trailing: Text(dinero(valor), style: Theme.of(context).textTheme.titleMedium));

  Widget historial(List<MapEntry<int, Movimiento>> filas) {
    final consulta = busqueda.trim().toLowerCase();
    final visibles = filas.where((fila) {
      final movimiento = fila.value;
      final coincideTexto = movimiento.descripcion.toLowerCase().contains(consulta) ||
          movimiento.categoria.toLowerCase().contains(consulta);
      return coincideTexto &&
          (tipo.isEmpty || movimiento.tipo == tipo) &&
          (categoria.isEmpty || movimiento.categoria == categoria);
    });
    return Column(children: [
      TextFormField(initialValue: busqueda,
        decoration: const InputDecoration(labelText: 'Buscar por descripción o categoría', prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => busqueda = v)),
      DropdownButtonFormField<String>(value: tipo, decoration: const InputDecoration(labelText: 'Tipo'),
        items: ['', 'Ingreso', 'Gasto'].map((t) => DropdownMenuItem(value: t, child: Text(t.isEmpty ? 'Todos' : t))).toList(),
        onChanged: (v) => setState(() => tipo = v!)),
      DropdownButtonFormField<String>(value: categoria, decoration: const InputDecoration(labelText: 'Categoría'),
        items: ['', ...widget.datos.categorias].map((c) => DropdownMenuItem(value: c, child: Text(c.isEmpty ? 'Todas' : c))).toList(),
        onChanged: (v) => setState(() => categoria = v!)),
      if (visibles.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('No hay movimientos con estos filtros.')),
      for (final fila in visibles) fichaMovimiento(fila, permiteEliminar: true),
    ]);
  }

  Widget fichaMovimiento(MapEntry<int, Movimiento> fila, {bool permiteEliminar = false}) {
    final movimiento = fila.value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(movimiento.descripcion.isEmpty ? movimiento.categoria : movimiento.descripcion),
      subtitle: Text('${movimiento.fecha.day}/${movimiento.fecha.month} · ${movimiento.tipo} · ${dinero(movimiento.monto)}'),
      onTap: () => editar(fila),
      trailing: permiteEliminar
          ? IconButton(tooltip: 'Eliminar movimiento', icon: const Icon(Icons.delete_outline),
              onPressed: () => eliminar(fila))
          : null,
    );
  }

  Widget reporte(List<MapEntry<int, Movimiento>> filas, int gastos) {
    final anterior = widget.datos.delMes(DateTime(mes.year, mes.month - 1));
    final porCategoria = <String,int>{};
    for (final fila in filas.where((e) => e.value.tipo == 'Gasto')) {
      porCategoria.update(fila.value.categoria, (v) => v + fila.value.monto, ifAbsent: () => fila.value.monto);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      cifra('Gastos del mes anterior', total(anterior, 'Gasto')),
      cifra('Cambio frente al mes anterior', gastos - total(anterior, 'Gasto')),
      const Divider(), const Text('Gastos por categoría'),
      if (gastos == 0) const Text('Todavía no hay gastos este mes.'),
      for (final grupo in porCategoria.entries) Padding(padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${grupo.key} · ${dinero(grupo.value)} · ${(100 * grupo.value / gastos).toStringAsFixed(1)} %'),
          LinearProgressIndicator(value: grupo.value / gastos),
        ])),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('MisFinanzas'), actions: [
      IconButton(tooltip: 'Añadir categoría', icon: const Icon(Icons.create_new_folder_outlined),
        onPressed: () => ingresarValor(esPresupuesto: false)),
    ]),
    body: AnimatedBuilder(animation: cambios, builder: (ctx, _) {
      final filas = widget.datos.delMes(mes);
      final ingresos = total(filas, 'Ingreso'), gastos = total(filas, 'Gasto');
      final limite = widget.datos.presupuesto(mes);
      return ListView(padding: const EdgeInsets.fromLTRB(16,12,16,100), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(tooltip: 'Mes anterior', icon: const Icon(Icons.chevron_left),
            onPressed: mes.year == 1900 && mes.month == 1 ? null : () => setState(() => mes = DateTime(mes.year, mes.month - 1))),
          Text('${meses[mes.month - 1]} de ${mes.year}', style: Theme.of(ctx).textTheme.titleMedium),
          IconButton(tooltip: 'Mes siguiente', icon: const Icon(Icons.chevron_right),
            onPressed: mes.year == 2100 && mes.month == 12 ? null : () => setState(() => mes = DateTime(mes.year, mes.month + 1))),
        ]),
        if (pagina == 0) ...[
          Card(child: Column(children: [cifra('Ingresos', ingresos), cifra('Gastos', gastos), cifra('Balance', ingresos - gastos)])),
          const SizedBox(height: 12),
          Text('Últimos cinco movimientos', style: Theme.of(ctx).textTheme.titleMedium),
          if (filas.isEmpty) const Text('Todavía no hay movimientos este mes.'),
          for (final fila in filas.take(5)) fichaMovimiento(fila),
        ],
        if (pagina == 1) historial(filas),
        if (pagina == 2) ...[
          cifra('Gastos del mes', gastos),
          if (limite == 0) const Text('Aún no has definido un presupuesto para este mes.')
          else ...[cifra('Presupuesto', limite), cifra(gastos > limite ? 'Exceso' : 'Disponible', (limite - gastos).abs()),
            LinearProgressIndicator(value: (gastos / limite).clamp(0.0, 1.0).toDouble()),
            Text('${(100 * gastos / limite).toStringAsFixed(1)} % utilizado')],
          TextButton(onPressed: () => ingresarValor(esPresupuesto: true), child: const Text('Ajustar presupuesto')),
        ],
        if (pagina == 3) reporte(filas, gastos),
      ]);
    }),
    floatingActionButton: FloatingActionButton(tooltip: 'Nuevo movimiento', onPressed: () => editar(), child: const Icon(Icons.add)),
    bottomNavigationBar: NavigationBar(selectedIndex: pagina,
      onDestinationSelected: (i) => setState(() => pagina = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Inicio'),
        NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Historial'),
        NavigationDestination(icon: Icon(Icons.savings_outlined), label: 'Presupuesto'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reportes'),
      ]),
  );
}
