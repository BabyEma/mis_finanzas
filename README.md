# MisFinanzas
Proyecto de COMP 2850 para registrar ingresos y gastos en dólares. Flutter construye la interfaz y Hive guarda la información en el dispositivo. Para las demostraciones utiliza datos ficticios.

## Abrir en VS Code
Descomprime la carpeta y abre la que contiene pubspec.yaml. Necesitas una versión estable de Flutter 3.35 o posterior disponible en la terminal. Ejecuta flutter doctor para comprobar tu instalación.

### Probar en Chrome
Desde la terminal de la carpeta del proyecto:

    flutter pub get
    flutter run -d chrome --web-port=7357

Usa siempre el mismo navegador y puerto para revisar tus datos guardados. La versión web incluye su archivo de inicio.

### Probar en Android
En Windows abre la carpeta del proyecto en VS Code. En PowerShell ejecuta:

    .\preparar_android.cmd

El script genera la carpeta Android si falta, instala dependencias, ejecuta las pruebas y lista los dispositivos. Si el emulador todavía está apagado, en VS Code abre la paleta de comandos y selecciona Flutter: Launch Emulator. Después ejecuta:

    flutter devices
    flutter run -d ID_DEL_DISPOSITIVO

Sustituye ID_DEL_DISPOSITIVO por el identificador de Android que muestre la terminal. Para la grabación sigue docs/demostracion.md.

## Pantallas
Las cuatro pestañas comparten el mes seleccionado. Inicio muestra los últimos cinco movimientos. Solo el historial aplica búsqueda y filtros. Los bocetos de las cinco pantallas y las historias de usuario están en docs/.

Ejecuta `flutter test` para comprobar montos, meses y lectura de datos después de cerrar y abrir Hive.

## Archivos
- lib/main.dart inicia Hive y abre las cajas movimientos y ajustes.
- lib/domain.dart representa movimientos y calcula totales. lib/store.dart valida y escribe en Hive. El dinero se guarda en centavos enteros.
- lib/movement_form.dart permite crear y editar movimientos.
- lib/home.dart muestra resumen, presupuesto mensual, historial y reportes. El botón de carpeta añade categorías. Toca una fila del historial para editarla.

## Recorrido de prueba
1. Define un presupuesto de $600 y registra un ingreso de $1,000.00 y un gasto de $150.25 en el mismo mes. El balance esperado es $849.75 y el presupuesto disponible es $449.75.
2. Añade la categoría Mascotas. Registra un segundo gasto de $49.75 en esa categoría. Los gastos suman $200.00. Reportes debe mostrar aproximadamente 24.9 % en Mascotas si el primer gasto usó otra categoría.
3. Busca la descripción, filtra por categoría y edita un movimiento. Cancela una eliminación y confirma otra. Comprueba que cambien los totales.
4. Cambia de mes y regresa. Cierra la aplicación y ábrela de nuevo. Verifica movimientos, presupuesto y categorías.
5. Prueba un monto cero, negativo o con tres decimales. El formulario debe pedir una corrección. Supera el presupuesto con un gasto ficticio para ver el exceso.

El ZIP contiene la base de código. Para la entrega final se requiere comprobarla en el dispositivo, mantener el historial en GitHub y preparar el video de demostración solicitado por el curso.

Conserva pubspec.lock después de ejecutar flutter pub get e inclúyelo en el ZIP y el repositorio. Registra los resultados reales en docs/pruebas-manuales.md.
