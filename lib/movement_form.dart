import 'package:flutter/material.dart';
import 'store.dart';
import 'domain.dart';

class Formulario extends StatefulWidget {
  const Formulario({super.key, required this.datos, required this.fecha, this.anterior});
  final FinanceStore datos;
  final DateTime fecha;
  final MapEntry<int, Movimiento>? anterior;

  @override
  State<Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<Formulario> {
  final form = GlobalKey<FormState>();
  late final anterior = widget.anterior?.value;
  late String tipo = anterior?.tipo ?? 'Gasto';
  late String categoria = anterior?.categoria ?? widget.datos.categorias.first;
  late DateTime fecha = anterior?.fecha ?? widget.fecha;
  late String descripcion = anterior?.descripcion ?? '';
  late String monto = anterior == null ? '' : dinero(anterior!.monto).substring(1);
  bool guardando = false;
  String? error;

  Future<void> guardar() async {
    if (guardando || !form.currentState!.validate()) return;
    setState(() => guardando = true);
    try {
      final movimiento = Movimiento(tipo, leerMonto(monto)!, descripcion.trim(), categoria, fecha);
      await widget.datos.guardar(movimiento, widget.anterior?.key);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() { guardando = false; error = 'No se pudo guardar. Inténtalo otra vez.'; });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(anterior == null ? 'Nuevo movimiento' : 'Editar movimiento')),
    body: Form(key: form, child: ListView(padding: const EdgeInsets.all(20), children: [
      SegmentedButton<String>(
        segments: const [ButtonSegment(value: 'Gasto', label: Text('Gasto')),
          ButtonSegment(value: 'Ingreso', label: Text('Ingreso'))],
        selected: {tipo}, onSelectionChanged: (v) => setState(() => tipo = v.first)),
      TextFormField(initialValue: monto, decoration: const InputDecoration(labelText: 'Monto en dólares'),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (v) => monto = v,
        validator: (v) => leerMonto(v ?? '') == null ? 'Escribe un monto positivo con hasta dos decimales.' : null),
      TextFormField(maxLength: 120, initialValue: descripcion, decoration: const InputDecoration(labelText: 'Descripción (opcional)'),
        onChanged: (v) => descripcion = v),
      DropdownButtonFormField<String>(initialValue: categoria, decoration: const InputDecoration(labelText: 'Categoría'),
        items: widget.datos.categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (c) => setState(() => categoria = c!)),
      ListTile(contentPadding: EdgeInsets.zero, title: const Text('Fecha'), subtitle: Text('${fecha.day}/${fecha.month}/${fecha.year}'),
        trailing: const Icon(Icons.calendar_month), onTap: () async {
          final valor = await showDatePicker(context: context, initialDate: fecha,
            firstDate: DateTime(fecha.year < 2000 ? fecha.year : 2000), lastDate: DateTime(2100, 12, 31));
          if (valor != null && mounted) setState(() => fecha = valor);
        }),
      if (error != null) Text(error!),
      FilledButton(onPressed: guardando ? null : guardar, child: Text(guardando ? 'Guardando…' : 'Guardar movimiento')),
    ])),
  );
}
