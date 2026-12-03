import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'finanzas.dart';
import 'inicio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final datos = Finanzas(await Hive.openBox<Map>('movimientos'),
      await Hive.openBox<dynamic>('ajustes'));
  runApp(MaterialApp(
    title: 'MisFinanzas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff155f55), useMaterial3: true),
    home: Inicio(datos: datos),
  ));
}
