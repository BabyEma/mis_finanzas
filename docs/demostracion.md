# Demostración de MisFinanzas

Usa un mes vacío y datos ficticios. Mantén visible el título del mes mientras navegas. Los valores de esta guía son resultados esperados para comparar con tu grabación.

| Pantalla | Qué hacer | Qué explicar |
| --- | --- | --- |
| Inicio | Muestra el mes y toca +. | «Hice MisFinanzas para saber cuánto dinero me queda y cuánto puedo gastar este mes». |
| Nuevo movimiento | Guarda un ingreso de 1000 en Salario. Luego registra 150.25 en Comida con la descripción Compra. | «Cada movimiento tiene tipo, monto, categoría y fecha. La descripción es opcional». |
| Presupuesto | Ajusta el presupuesto a 600. | «De los 600 dólares puedo gastar 449.75 más. El ingreso cuenta para el balance y el gasto reduce el presupuesto». |
| Historial | Añade la categoría Mascotas con la carpeta superior. Registra 49.75 para Arena. Busca Arena y toca la fila. Cambia el monto a 50, guarda y vuelve a editarlo a 49.75. | «Puedo corregir una compra sin crear una fila adicional». |
| Reportes | Muestra los gastos por categoría. | «Gasté 200 dólares. Comida representa el 75.1 % y Mascotas el 24.9 %». |
| Inicio | Cierra y abre la app en el mismo dispositivo. Vuelve al mes de la demostración. | «El balance sigue en 800 dólares. Hive conserva los movimientos, el presupuesto y las categorías en el dispositivo». |

Si muestras el código, abre lib/main.dart para enseñar cómo se abren las dos cajas de Hive. En lib/domain.dart, muestra que 49.75 se guarda como 4975 centavos. En el video usa los resultados que veas en tu dispositivo.

## Distribución sugerida para siete minutos

| Tiempo | Qué mostrar en vivo |
| --- | --- |
| 0:00–0:35 | Presenta el problema y abre la aplicación en Android. |
| 0:35–2:00 | En VS Code abre main.dart, domain.dart y store.dart. Sigue un gasto desde su mapa hasta la caja Hive. Muestra home.dart, movement_form.dart y las tres pruebas. |
| 2:00–3:15 | Registra el ingreso y la compra de la tabla. Enseña el balance mensual. |
| 3:15–4:30 | Crea Mascotas, registra Arena, filtra y edita. Cancela una eliminación para conservar el gasto. |
| 4:30–5:35 | Fija el presupuesto en 600 y compara el disponible con el balance. Enseña el desglose y cambia de mes. |
| 5:35–6:30 | Regresa al mes original. Cierra la app, vuelve a abrirla sin red y enseña los registros guardados. |
| 6:30–7:00 | Muestra el resultado real de flutter test y el historial del repositorio. Resume qué aprendiste al guardar dinero en centavos. |
