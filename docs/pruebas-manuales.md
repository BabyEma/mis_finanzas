# Pruebas en Android
Estado inicial de todos los casos: pendientes de ejecución. Usa dos meses vacíos y datos ficticios. Anota la fecha, el dispositivo y el resultado observado en la última columna. Guarda las capturas en docs/capturas/.

| Caso | Acción | Resultado esperado | Observado |
| --- | --- | --- | --- |
| Importe | Intenta guardar vacío, 0, -5, 2.345 y 1,000.00. Prueba después 12,50 y 12.50. | Solo los últimos dos son válidos, ambos equivalen a 1250 centavos. | |
| Inicio | En un mes vacío registra 1500 de ingreso y 85 de gasto. Edita el gasto a 90. | Dos registros. Balance 1410 y gastos 90. | |
| Categorías | Añade Mascotas. Intenta añadir mascotas y Todas. | Solo la primera se añade. | |
| Historial | Busca por descripción y categoría, combina filtros y busca un término inexistente. | El historial muestra coincidencias o estado vacío. Inicio conserva sus totales. | |
| Eliminar | Crea un gasto temporal, cancela su eliminación y luego confírmala. | La primera acción conserva el registro. La segunda actualiza el total. | |
| Presupuesto | Con 90 gastados fija el límite en 60. Cambia al mes siguiente. | Exceso 30, 150 % utilizado y barra llena. El nuevo mes no tiene presupuesto. | |
| Reportes | En el mes siguiente registra un gasto de 30. | Una categoría al 100 % y diferencia de −60 frente al mes anterior. | |
| Reinicio | Cierra por completo, desconecta la red y abre la aplicación instalada. | El mes original conserva sus movimientos, la categoría y el presupuesto. | |
| Orden | En un mes vacío añade seis movimientos con fechas distintas. | Inicio muestra los cinco más recientes, Historial muestra seis. | |
