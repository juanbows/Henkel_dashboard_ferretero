# Datos de la aplicación

La API (`app/api/base_local.py`) lee de esta carpeta la base unificada en Excel:
`Henkel_ferretero_base_unificada_2026-12-03.xlsx` (hojas Rutas, Tiendas, Rutero y Ventas).
Si hay varios, toma el `*base_unificada*.xlsx` más reciente; la variable de entorno
`BASE_EXCEL` permite indicar otro archivo.

El Excel contiene datos personales de clientes (NIT, nombres, direcciones) y su uso está
sujeto a la Ley 1581 de 2012: solo para el equipo que opera el dashboard.

`.cache/` la crea la API (una base DuckDB armada a partir del Excel) y no se versiona.
