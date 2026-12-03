import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'store.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final datos = FinanceStore(await Hive.openBox<Map>('movimientos'),
      await Hive.openBox<dynamic>('ajustes'));
  runApp(MaterialApp(
    title: 'MisFinanzas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff155f55), useMaterial3: true),
    home: Inicio(datos: datos),
  ));
}
